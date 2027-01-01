using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging.Abstractions;
using Thiyabi.Api.Infrastructure.Verify;

namespace Thiyabi.IntegrationTests;

// ChinqIT's answers as its API v2 documentation describes them, played by a stub. No real message is sent.
public sealed class CodeSenderTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    [Fact]
    public async Task Sending_posts_the_documented_fields_with_the_key_and_returns_the_message_id()
    {
        var stub = new Stub(HttpStatusCode.OK, """{"success":true,"messageId":"9f1c","expiresIn":300}""");
        var sender = Chinqit(stub);
        var challenge = Guid.NewGuid();

        var id = await sender.SendAsync(challenge, "+22222000031", "whatsapp", 4, TimeSpan.FromMinutes(5), 5, "ar", "abcdefghijk", default);

        Assert.Equal("9f1c", id);
        Assert.Equal("https://sms.chinqit.com/api/v2/code", stub.Request!.RequestUri!.ToString());
        Assert.Equal("test-key", stub.Request.Headers.GetValues("X-API-Key").Single());
        Assert.Equal($"{challenge}-whatsapp", stub.Request.Headers.GetValues("Idempotency-Key").Single());
        var body = JsonDocument.Parse(stub.Body!).RootElement;
        Assert.Equal("+22222000031", body.GetProperty("phoneNumber").GetString());
        Assert.Equal("whatsapp", body.GetProperty("channel").GetString());
        Assert.Equal(4, body.GetProperty("codeLength").GetInt32());
        Assert.Equal(300, body.GetProperty("expiresIn").GetInt32());
        Assert.Equal(5, body.GetProperty("maxAttempts").GetInt32());
        Assert.Equal("ar", body.GetProperty("language").GetString());
        Assert.Equal(JsonValueKind.Null, body.GetProperty("hash").ValueKind); // the SMS hash means nothing on WhatsApp
    }

    [Fact]
    public async Task A_refused_send_is_reported_so_the_api_can_try_sms()
    {
        var sender = Chinqit(new Stub(HttpStatusCode.Forbidden, """{"success":false,"message":"WhatsApp not enabled"}"""));

        await Assert.ThrowsAsync<CodeNotSentException>(() =>
            sender.SendAsync(Guid.NewGuid(), "+22222000031", "whatsapp", 4, TimeSpan.FromMinutes(5), 5, "ar", null, default));
    }

    [Theory]
    [InlineData(HttpStatusCode.OK, """{"success":true,"verified":true}""", CodeCheck.Verified)]
    [InlineData(HttpStatusCode.BadRequest, """{"success":false,"code":"OTP_INVALID","retriesLeft":2}""", CodeCheck.Invalid)]
    [InlineData(HttpStatusCode.BadRequest, """{"success":false,"code":"OTP_ATTEMPTS_EXHAUSTED"}""", CodeCheck.Exhausted)]
    [InlineData(HttpStatusCode.NotFound, """{"success":false,"code":"OTP_NOT_FOUND"}""", CodeCheck.Expired)]
    [InlineData(HttpStatusCode.TooManyRequests, """{"success":false,"code":"OTP_VERIFY_LOCKED","retryAfter":60}""", CodeCheck.Exhausted)]
    public async Task Checking_maps_each_documented_answer(HttpStatusCode status, string answer, CodeCheck expected)
    {
        var stub = new Stub(status, answer);

        var result = await Chinqit(stub).CheckAsync("+22222000031", "sms", "1234", default);

        Assert.Equal(expected, result);
        Assert.Equal("https://sms.chinqit.com/api/v2/check", stub.Request!.RequestUri!.ToString());
        var body = JsonDocument.Parse(stub.Body!).RootElement;
        Assert.Equal("1234", body.GetProperty("otp").GetString());
        Assert.Equal("sms", body.GetProperty("channel").GetString());
    }

    [Fact]
    public async Task When_whatsapp_fails_the_code_goes_by_sms()
    {
        var api = fixture.Api.WithWebHostBuilder(host => host.ConfigureTestServices(services =>
            services.AddSingleton<ICodeSender, WhatsAppDown>()));

        var response = await api.CreateClient().PostAsJsonAsync("/v1/auth/otp", new { phone = "+22249999901", purpose = "login" });

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("sms", (await response.Content.ReadFromJsonAsync<JsonElement>()).GetProperty("channel").GetString());
    }

    private static ChinqitCodeSender Chinqit(Stub stub)
    {
        var http = new HttpClient(stub) { BaseAddress = new Uri("https://sms.chinqit.com/api/v2/") };
        http.DefaultRequestHeaders.Add("X-API-Key", "test-key");
        return new ChinqitCodeSender(http, NullLogger<ChinqitCodeSender>.Instance);
    }

    private sealed class Stub(HttpStatusCode status, string answer) : HttpMessageHandler
    {
        public HttpRequestMessage? Request { get; private set; }

        public string? Body { get; private set; }

        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Request = request;
            Body = request.Content is null ? null : await request.Content.ReadAsStringAsync(cancellationToken);
            return new HttpResponseMessage(status) { Content = new StringContent(answer, Encoding.UTF8, "application/json") };
        }
    }

    private sealed class WhatsAppDown : ICodeSender
    {
        public Task<string?> SendAsync(Guid challengeId, string phone, string channel, int codeLength, TimeSpan expiresIn, int maxAttempts,
            string language, string? smsHash, CancellationToken cancellationToken) =>
            channel == Verify.WhatsApp ? throw new CodeNotSentException("down") : Task.FromResult<string?>("sms-1");

        public Task<CodeCheck> CheckAsync(string phone, string channel, string code, CancellationToken cancellationToken) =>
            Task.FromResult(CodeCheck.Invalid);
    }
}
