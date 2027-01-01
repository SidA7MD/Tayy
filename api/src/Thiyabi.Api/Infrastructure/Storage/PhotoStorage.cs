using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using Microsoft.Extensions.Options;

namespace Thiyabi.Api.Infrastructure.Storage;

/// <summary>Where a phone sends one photo, and the headers it must send with it.</summary>
public sealed record UploadLink(string Url, Dictionary<string, string> Headers);

/// <summary>Photos never pass through the API: the phone gets a link and sends the file to storage itself.</summary>
public interface IPhotoStorage
{
    /// <summary>A link for one PUT of exactly this type and size, once, for ten minutes.</summary>
    UploadLink LinkFor(string objectKey, string contentType, int sizeBytes, HttpRequest request);
}

public sealed class StorageOptions
{
    /// <summary>Address of an S3-compatible store (Storage__Endpoint). Empty on your computer: photos go to a temporary folder.</summary>
    public string Endpoint { get; set; } = "";

    public string Bucket { get; set; } = "";

    public string Region { get; set; } = "us-east-1";

    public string Key { get; set; } = "";

    public string Secret { get; set; } = "";
}

/// <summary>
/// Signs links as every S3-compatible store reads them (AWS Signature Version 4, in the address). The type and the size are
/// part of the signature, and "If-None-Match: *" makes the store refuse a second upload to the same place.
/// </summary>
public sealed class S3PhotoStorage(IOptions<StorageOptions> options, TimeProvider time) : IPhotoStorage
{
    public static readonly TimeSpan Lifetime = TimeSpan.FromMinutes(10);
    private const string Signed = "content-length;content-type;host;if-none-match";

    public UploadLink LinkFor(string objectKey, string contentType, int sizeBytes, HttpRequest request)
    {
        var to = options.Value;
        if (to.Endpoint.Length == 0 || to.Bucket.Length == 0 || to.Key.Length == 0 || to.Secret.Length == 0)
        {
            throw new InvalidOperationException("Photos need Storage__Endpoint, Storage__Bucket, Storage__Key and Storage__Secret.");
        }

        var endpoint = new Uri(to.Endpoint);
        var at = time.GetUtcNow().UtcDateTime;
        var stamp = at.ToString("yyyyMMdd'T'HHmmss'Z'", CultureInfo.InvariantCulture);
        var scope = $"{stamp[..8]}/{to.Region}/s3/aws4_request";
        var path = $"/{to.Bucket}/{string.Join('/', objectKey.Split('/').Select(Uri.EscapeDataString))}";
        var query = string.Join('&',
            "X-Amz-Algorithm=AWS4-HMAC-SHA256",
            $"X-Amz-Credential={Uri.EscapeDataString($"{to.Key}/{scope}")}",
            $"X-Amz-Date={stamp}",
            $"X-Amz-Expires={(int)Lifetime.TotalSeconds}",
            $"X-Amz-SignedHeaders={Uri.EscapeDataString(Signed)}");
        var canonical = string.Join('\n',
            "PUT", path, query,
            $"content-length:{sizeBytes.ToString(CultureInfo.InvariantCulture)}", $"content-type:{contentType}", $"host:{endpoint.Authority}", "if-none-match:*", "",
            Signed, "UNSIGNED-PAYLOAD");
        var toSign = string.Join('\n', "AWS4-HMAC-SHA256", stamp, scope, Hex(SHA256.HashData(Encoding.UTF8.GetBytes(canonical))));
        var key = new[] { stamp[..8], to.Region, "s3", "aws4_request" }
            .Aggregate(Encoding.UTF8.GetBytes("AWS4" + to.Secret), (secret, part) => HMACSHA256.HashData(secret, Encoding.UTF8.GetBytes(part)));
        var signature = Hex(HMACSHA256.HashData(key, Encoding.UTF8.GetBytes(toSign)));
        return new UploadLink(
            $"{endpoint.Scheme}://{endpoint.Authority}{path}?{query}&X-Amz-Signature={signature}",
            new() { ["Content-Type"] = contentType, ["If-None-Match"] = "*" });
    }

    private static string Hex(byte[] bytes) => Convert.ToHexStringLower(bytes);
}

/// <summary>Your computer and the tests: the same promises, kept by the API itself, in the temporary folder.</summary>
public sealed class LocalPhotoStorage(TimeProvider time) : IPhotoStorage
{
    private const string Path = "/local-photos";
    private readonly byte[] _secret = RandomNumberGenerator.GetBytes(32);

    public static string Folder { get; } = System.IO.Path.Combine(System.IO.Path.GetTempPath(), "thiyabi-photos");

    public UploadLink LinkFor(string objectKey, string contentType, int sizeBytes, HttpRequest request)
    {
        var until = (time.GetUtcNow() + S3PhotoStorage.Lifetime).ToUnixTimeSeconds();
        var query = $"key={Uri.EscapeDataString(objectKey)}&size={sizeBytes}&until={until}&proof={Proof(objectKey, contentType, sizeBytes, until)}";
        return new UploadLink(
            $"{request.Scheme}://{request.Host}{Path}?{query}",
            new() { ["Content-Type"] = contentType, ["If-None-Match"] = "*" });
    }

    public void Map(IEndpointRouteBuilder app) => app.MapPut(Path, async (string key, int size, long until, string proof, HttpRequest request) =>
    {
        var expected = Encoding.UTF8.GetBytes(Proof(key, request.ContentType ?? "", size, until));
        if (!CryptographicOperations.FixedTimeEquals(expected, Encoding.UTF8.GetBytes(proof))
            || until < time.GetUtcNow().ToUnixTimeSeconds() || request.ContentLength != size)
        {
            return Results.StatusCode(StatusCodes.Status403Forbidden);
        }

        Directory.CreateDirectory(Folder);
        var file = System.IO.Path.Combine(Folder, key.Replace('/', '-')); // the proof covers the key: only names made here
        try
        {
            await using var target = new FileStream(file, FileMode.CreateNew);
            await request.Body.CopyToAsync(target, request.HttpContext.RequestAborted);
            return Results.Ok();
        }
        catch (IOException) when (File.Exists(file))
        {
            return Results.StatusCode(StatusCodes.Status412PreconditionFailed);
        }
    });

    private string Proof(string key, string contentType, int size, long until) =>
        Convert.ToHexStringLower(HMACSHA256.HashData(_secret, Encoding.UTF8.GetBytes($"{key}\n{contentType}\n{size}\n{until}")));
}

public static class PhotoStorage
{
    public static IServiceCollection AddPhotoStorage(this IServiceCollection services, IConfiguration configuration, IHostEnvironment environment)
    {
        services.Configure<StorageOptions>(configuration.GetSection("Storage"));
        return UsesFolder(configuration, environment)
            ? services.AddSingleton<IPhotoStorage, LocalPhotoStorage>()
            : services.AddSingleton<IPhotoStorage, S3PhotoStorage>();
    }

    public static WebApplication MapLocalPhotos(this WebApplication app)
    {
        (app.Services.GetRequiredService<IPhotoStorage>() as LocalPhotoStorage)?.Map(app);
        return app;
    }

    private static bool UsesFolder(IConfiguration configuration, IHostEnvironment environment) =>
        (environment.IsDevelopment() || environment.IsEnvironment("Testing")) && string.IsNullOrEmpty(configuration["Storage:Endpoint"]);
}
