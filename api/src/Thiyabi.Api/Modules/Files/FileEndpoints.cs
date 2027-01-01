using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Storage;

namespace Thiyabi.Api.Modules.Files;

/// <summary>Contract: FileRequest.</summary>
public sealed record FileRequest(string? Purpose, string? ContentType, long? SizeBytes);

/// <summary>Contract: FileUpload.</summary>
public sealed record FileUpload(Guid FileId, string UploadUrl, Dictionary<string, string> Headers);

/// <summary>createFile, for the phone apps. A photo belongs to whoever asked for its link, and can be attached once.</summary>
public static class FileEndpoints
{
    public const int MostBytes = 5 * 1024 * 1024;
    private const int MostPhotos = 5;

    public static RouteGroupBuilder MapFiles(this RouteGroupBuilder v1)
    {
        v1.MapPost("/files", CreateFile).WithName("createFile").RequireAuthorization(Auth.Phones);
        return v1;
    }

    private static async Task<Results<Created<FileUpload>, ProblemHttpResult>> CreateFile(
        FileRequest body, ClaimsPrincipal user, HttpRequest request, ThiyabiDb db, IPhotoStorage storage, TimeProvider time,
        CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.Purpose is not ("issue_photo" or "delivery_photo" or "driver_photo")) errors["purpose"] = ["one_of:issue_photo,delivery_photo,driver_photo"];
        if (body.ContentType is not ("image/jpeg" or "image/webp")) errors["contentType"] = ["one_of:image/jpeg,image/webp"];
        if (body.SizeBytes is not >= 1) errors["sizeBytes"] = ["at_least:1"];
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        if (body.Purpose != "issue_photo" && !user.HasClaim("app", Auth.Apps.Driver))
        {
            return Problems.Refuse(StatusCodes.Status403Forbidden, ErrorCodes.Forbidden, "Only drivers send this photo");
        }

        if (body.SizeBytes > MostBytes)
        {
            return Problems.Refuse(StatusCodes.Status422UnprocessableEntity, ErrorCodes.FileTooLarge, "5 MB at most");
        }

        var now = time.GetUtcNow();
        var file = new StoredFile
        {
            Id = Guid.CreateVersion7(now),
            Purpose = body.Purpose!,
            ContentType = body.ContentType!,
            SizeBytes = (int)body.SizeBytes!.Value,
            UploadedBy = Sessions.UserId(user),
            CreatedAt = now.UtcDateTime,
        };
        file.ObjectKey = $"{file.Purpose}/{now.UtcDateTime:yyyy-MM}/{file.Id}{(file.ContentType == "image/webp" ? ".webp" : ".jpg")}";
        var link = storage.LinkFor(file.ObjectKey, file.ContentType, file.SizeBytes, request);
        db.Files.Add(file);
        await db.SaveChangesAsync(cancellationToken);
        return TypedResults.Created((string?)null, new FileUpload(file.Id, link.Url, link.Headers));
    }

    /// <summary>The photos of a new problem. Null when one is not this person's, or already tells another story.</summary>
    public static async Task<List<StoredFile>?> TakeAsync(
        ThiyabiDb db, List<Guid>? ids, Guid userId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var asked = ids?.Distinct().ToList() ?? [];
        if (asked.Count > MostPhotos)
        {
            return null;
        }

        var files = asked.Count == 0
            ? []
            : await db.Files.Where(f => asked.Contains(f.Id) && f.UploadedBy == userId && f.Purpose == "issue_photo" && f.Issues.Count == 0)
                .ToListAsync(cancellationToken);
        if (files.Count != asked.Count)
        {
            return null;
        }

        foreach (var file in files)
        {
            file.UploadedAt ??= now.UtcDateTime;
        }

        return files;
    }
}
