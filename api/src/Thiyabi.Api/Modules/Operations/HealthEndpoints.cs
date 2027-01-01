using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.Api.Modules.Operations;

/// <summary>getHealth and getReadiness: outside /v1, for the deploy and monitoring.</summary>
public static class HealthEndpoints
{
    private const string ReadyTag = "ready";

    public record Health(string Status);

    public static IServiceCollection AddHealth(this IServiceCollection services)
    {
        services.AddHealthChecks()
            .AddCheck<DatabaseCheck>("database", tags: [ReadyTag], timeout: TimeSpan.FromSeconds(3));
        return services;
    }

    public static IEndpointRouteBuilder MapHealth(this IEndpointRouteBuilder app)
    {
        app.MapGet("/healthz", GetHealth).WithName("getHealth");
        app.MapGet("/readyz", GetReadiness).WithName("getReadiness");
        return app;
    }

    // Alive as long as the process runs: a slow database must not get the API restarted.
    private static Ok<Health> GetHealth() => TypedResults.Ok(new Health("ok"));

    private static async Task<Results<Ok<Health>, ProblemHttpResult>> GetReadiness(
        HealthCheckService checks, CancellationToken cancellationToken)
    {
        var report = await checks.CheckHealthAsync(check => check.Tags.Contains(ReadyTag), cancellationToken);
        if (report.Status == HealthStatus.Healthy)
        {
            return TypedResults.Ok(new Health("ok"));
        }

        return Problems.Refuse(StatusCodes.Status503ServiceUnavailable, ErrorCodes.NotReady, "Not ready");
    }

    private sealed class DatabaseCheck(ThiyabiDb db) : IHealthCheck
    {
        public async Task<HealthCheckResult> CheckHealthAsync(HealthCheckContext context, CancellationToken cancellationToken = default) =>
            await db.Database.CanConnectAsync(cancellationToken)
                ? HealthCheckResult.Healthy()
                : HealthCheckResult.Unhealthy("The database does not answer.");
    }
}
