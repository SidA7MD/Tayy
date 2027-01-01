using System.Net;
using System.Net.Http.Json;
using System.Security.Claims;
using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Testcontainers.PostgreSql;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;

namespace Thiyabi.IntegrationTests;

// The real middleware and problems, a migrated database, and one test operation that counts its runs.
public sealed class IdempotencyTests : IAsyncLifetime
{
    private static readonly string Mariem = "01970000-0000-7000-8000-000000000031";
    private static readonly string Cheikh = "01970000-0000-7000-8000-000000000032";

    private readonly PostgreSqlContainer _server = new PostgreSqlBuilder("postgis/postgis:17-3.5").Build();
    private readonly Clock _clock = new() { Now = new DateTimeOffset(2026, 12, 31, 12, 0, 0, TimeSpan.Zero) };
    private WebApplication _app = null!;
    private HttpClient _client = null!;
    private int _runs;
    private TaskCompletionSource? _hold;
    private TaskCompletionSource? _holding;

    public async Task InitializeAsync()
    {
        await _server.StartAsync();
        var connectionString = _server.GetConnectionString();
        await using (var db = Context(connectionString))
        {
            await db.Database.MigrateAsync();
        }

        var builder = WebApplication.CreateBuilder();
        builder.WebHost.UseTestServer();
        builder.Services.AddDbContext<ThiyabiDb>(options => options.UseNpgsql(connectionString, npgsql => npgsql.UseNetTopologySuite()));
        builder.Services.AddSingleton<TimeProvider>(_clock);
        builder.Services.AddThiyabiProblems();

        _app = builder.Build();
        _app.UseThiyabiProblems();
        _app.Use((context, next) =>
        {
            if (context.Request.Headers.TryGetValue("X-Test-User", out var user))
            {
                context.User = new ClaimsPrincipal(new ClaimsIdentity([new Claim("sub", user.ToString())], "test"));
            }

            return next(context);
        });
        _app.UseIdempotency();
        _app.MapPost("/things", Create).WithIdempotency();
        await _app.StartAsync();
        _client = _app.GetTestClient();
    }

    public async Task DisposeAsync()
    {
        await _app.DisposeAsync();
        await _server.DisposeAsync();
    }

    [Fact]
    public async Task The_same_key_twice_returns_the_first_answer_and_runs_once()
    {
        var key = Guid.NewGuid();

        var first = await Send(Mariem, key, "boubou");
        var second = await Send(Mariem, key, "boubou");

        Assert.Equal(HttpStatusCode.Created, first.StatusCode);
        Assert.Equal(HttpStatusCode.Created, second.StatusCode);
        await AssertSameJson(first, second);
        Assert.Equal(1, _runs);
    }

    [Fact]
    public async Task The_same_key_for_another_request_is_a_conflict()
    {
        var key = Guid.NewGuid();
        await Send(Mariem, key, "boubou");

        var response = await Send(Mariem, key, "melhfa");

        await AssertProblem(response, HttpStatusCode.Conflict, ErrorCodes.IdempotencyConflict);
        Assert.Equal(1, _runs);
    }

    [Fact]
    public async Task The_same_key_while_the_first_still_runs_is_work_in_progress()
    {
        var key = Guid.NewGuid();
        _hold = new TaskCompletionSource();
        _holding = new TaskCompletionSource();

        var first = Send(Mariem, key, "boubou");
        await _holding.Task;
        var meanwhile = await Send(Mariem, key, "boubou");
        _hold.SetResult();
        await first;

        await AssertProblem(meanwhile, HttpStatusCode.Conflict, ErrorCodes.WorkInProgress);
        Assert.Equal(HttpStatusCode.Created, (await Send(Mariem, key, "boubou")).StatusCode);
        Assert.Equal(1, _runs);
    }

    [Fact]
    public async Task A_key_whose_request_died_with_the_server_can_be_used_again()
    {
        var key = Guid.NewGuid();
        await Send(Mariem, key, "boubou");
        await using (var db = Context(_server.GetConnectionString()))
        {
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"update idempotency_keys set response_code = null, response_body = null where key = {key}");
        }

        await AssertProblem(await Send(Mariem, key, "boubou"), HttpStatusCode.Conflict, ErrorCodes.WorkInProgress);
        _clock.Now += Idempotency.GivenUpAfter + TimeSpan.FromSeconds(1);
        Assert.Equal(HttpStatusCode.Created, (await Send(Mariem, key, "boubou")).StatusCode);
        Assert.Equal(2, _runs);
    }

    [Fact]
    public async Task A_crash_releases_the_key_so_the_retry_runs_again()
    {
        var key = Guid.NewGuid();

        var crashed = await Send(Mariem, key, "crash");
        Assert.Equal(HttpStatusCode.InternalServerError, crashed.StatusCode);

        await Send(Mariem, key, "crash");
        Assert.Equal(2, _runs);
    }

    [Fact]
    public async Task A_refusal_is_kept_and_replayed_as_a_problem()
    {
        var key = Guid.NewGuid();

        var first = await Send(Mariem, key, "full");
        var second = await Send(Mariem, key, "full");

        await AssertProblem(second, HttpStatusCode.Conflict, ErrorCodes.SlotFull);
        await AssertSameJson(first, second);
        Assert.Equal(1, _runs);
    }

    [Fact]
    public async Task Two_people_may_use_the_same_key()
    {
        var key = Guid.NewGuid();

        await Send(Mariem, key, "boubou");
        await Send(Cheikh, key, "boubou");

        Assert.Equal(2, _runs);
    }

    [Fact]
    public async Task A_key_is_forgotten_after_48_hours()
    {
        var key = Guid.NewGuid();
        await Send(Mariem, key, "boubou");

        _clock.Now += Idempotency.KeptFor + TimeSpan.FromMinutes(1);
        await Send(Mariem, key, "boubou");

        Assert.Equal(2, _runs);
    }

    [Fact]
    public async Task A_missing_key_is_refused_before_any_work()
    {
        var response = await Send(Mariem, key: null, "boubou");

        var problem = await AssertProblem(response, HttpStatusCode.BadRequest, ErrorCodes.ValidationFailed);
        Assert.True(problem.GetProperty("errors").TryGetProperty(Idempotency.Header, out _));
        Assert.Equal(0, _runs);
    }

    [Fact]
    public async Task Without_a_user_it_is_unauthenticated()
    {
        var response = await Send(user: null, Guid.NewGuid(), "boubou");

        await AssertProblem(response, HttpStatusCode.Unauthorized, ErrorCodes.Unauthenticated);
        Assert.Equal(0, _runs);
    }

    private async Task<IResult> Create(Thing thing)
    {
        Interlocked.Increment(ref _runs);
        if (_hold is { } hold)
        {
            _holding!.SetResult();
            await hold.Task;
        }

        return thing.Name switch
        {
            "crash" => throw new InvalidOperationException("boom"),
            "full" => Problems.Refuse(StatusCodes.Status409Conflict, ErrorCodes.SlotFull, "Slot is full"),
            _ => TypedResults.Created($"/things/{Guid.NewGuid()}", new { id = Guid.NewGuid(), thing.Name }),
        };
    }

    private Task<HttpResponseMessage> Send(string? user, Guid? key, string name)
    {
        var request = new HttpRequestMessage(HttpMethod.Post, "/things") { Content = JsonContent.Create(new Thing(name)) };
        if (user is not null)
        {
            request.Headers.Add("X-Test-User", user);
        }

        if (key is not null)
        {
            request.Headers.Add(Idempotency.Header, key.ToString());
        }

        return _client.SendAsync(request);
    }

    private static async Task<JsonElement> AssertProblem(HttpResponseMessage response, HttpStatusCode status, string code)
    {
        Assert.Equal(status, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        var problem = JsonDocument.Parse(await response.Content.ReadAsStringAsync()).RootElement;
        Assert.Equal(code, problem.GetProperty("code").GetString());
        return problem;
    }

    // The database keeps the answer as jsonb, which may reorder keys: the replay is the same JSON, not the same bytes.
    private static async Task AssertSameJson(HttpResponseMessage first, HttpResponseMessage second)
    {
        var expected = JsonNode.Parse(await first.Content.ReadAsStringAsync());
        var actual = JsonNode.Parse(await second.Content.ReadAsStringAsync());
        Assert.True(JsonNode.DeepEquals(expected, actual), $"{expected?.ToJsonString()} differs from {actual?.ToJsonString()}");
    }

    private static ThiyabiDb Context(string connectionString) => new(new DbContextOptionsBuilder<ThiyabiDb>()
        .UseNpgsql(connectionString, npgsql => npgsql.UseNetTopologySuite()).Options);

    public sealed record Thing(string Name);

    private sealed class Clock : TimeProvider
    {
        public DateTimeOffset Now { get; set; }

        public override DateTimeOffset GetUtcNow() => Now;
    }
}
