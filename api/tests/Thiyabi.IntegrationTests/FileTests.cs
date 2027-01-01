using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Options;
using Thiyabi.Api.Infrastructure.Storage;

namespace Thiyabi.IntegrationTests;

public sealed class FileTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly byte[] Photo = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4];

    [Fact]
    public async Task A_photo_goes_straight_to_storage_with_a_link_that_works_once()
    {
        var driver = await fixture.DriverAsync(ApiFixture.SidiBrahim);

        var link = await driver.PostAsJsonAsync("/v1/files", new { purpose = "issue_photo", contentType = "image/jpeg", sizeBytes = Photo.Length })
            .Json(HttpStatusCode.Created);

        Assert.Equal(HttpStatusCode.Forbidden, (await Upload(link, [.. Photo, 5])).StatusCode); // another size
        Assert.Equal(HttpStatusCode.Forbidden, (await Upload(link, Photo, "image/png")).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await Upload(link, Photo)).StatusCode);
        Assert.Equal(HttpStatusCode.PreconditionFailed, (await Upload(link, Photo)).StatusCode);
    }

    [Fact]
    public async Task Wrong_and_big_files_are_refused()
    {
        var driver = await fixture.DriverAsync(ApiFixture.SidiBrahim);
        var customer = await fixture.CustomerAsync(ApiFixture.Mariem);

        var wrong = await driver.PostAsJsonAsync("/v1/files", new { purpose = "x", contentType = "image/png", sizeBytes = 0 })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["contentType", "purpose", "sizeBytes"], wrong.Fields());
        await driver.PostAsJsonAsync("/v1/files", new { purpose = "issue_photo", contentType = "image/webp", sizeBytes = (5 * 1024 * 1024) + 1 })
            .Problem(HttpStatusCode.UnprocessableEntity, "file_too_large");
        await customer.PostAsJsonAsync("/v1/files", new { purpose = "driver_photo", contentType = "image/webp", sizeBytes = 10 })
            .Problem(HttpStatusCode.Forbidden, "forbidden");
        await fixture.Api.CreateClient().PostAsJsonAsync("/v1/files", new { }).Problem(HttpStatusCode.Unauthorized, "unauthenticated");
    }

    [Fact]
    public void The_real_link_signs_the_type_the_size_and_a_single_use()
    {
        var storage = new S3PhotoStorage(
            Options.Create(new StorageOptions { Endpoint = "https://s3.example.com", Bucket = "thiyabi", Region = "eu", Key = "id", Secret = "hidden" }),
            TimeProvider.System);

        var link = storage.LinkFor("issue_photo/2027-01/a.jpg", "image/jpeg", 8, new DefaultHttpContext().Request);
        var bigger = storage.LinkFor("issue_photo/2027-01/a.jpg", "image/jpeg", 9, new DefaultHttpContext().Request);

        Assert.StartsWith("https://s3.example.com/thiyabi/issue_photo/2027-01/a.jpg?X-Amz-Algorithm=AWS4-HMAC-SHA256&", link.Url, StringComparison.Ordinal);
        Assert.Contains("X-Amz-Expires=600", link.Url, StringComparison.Ordinal);
        Assert.DoesNotContain("hidden", link.Url, StringComparison.Ordinal);
        Assert.Equal("*", link.Headers["If-None-Match"]);
        Assert.NotEqual(link.Url[^64..], bigger.Url[^64..]);
    }

    private async Task<HttpResponseMessage> Upload(JsonElement link, byte[] bytes, string contentType = "image/jpeg")
    {
        var content = new ByteArrayContent(bytes);
        content.Headers.ContentType = new MediaTypeHeaderValue(contentType);
        return await fixture.Api.CreateClient().PutAsync(new Uri(link.GetProperty("uploadUrl").GetString()!).PathAndQuery, content);
    }
}
