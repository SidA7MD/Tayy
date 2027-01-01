using Thiyabi.Api.Infrastructure.Database;

namespace Thiyabi.Api.Modules.Slots;

/// <summary>
/// Opens the pickup windows when the worker starts, then every night at 00:10 (docs/03-api.md, "Background jobs").
/// A failure is logged and tried again five minutes later.
/// </summary>
public sealed class OpenWindowsJob(IServiceScopeFactory scopes, TimeProvider time, ILogger<OpenWindowsJob> logger) : BackgroundService
{
    private static readonly TimeSpan At = new(0, 10, 0);
    private static readonly TimeSpan RetryAfter = TimeSpan.FromMinutes(5);

    /// <summary>From now to the next 00:10.</summary>
    public static TimeSpan UntilNextRun(DateTimeOffset now)
    {
        var sinceMidnight = now.UtcDateTime.TimeOfDay;
        return sinceMidnight < At ? At - sinceMidnight : TimeSpan.FromDays(1) + At - sinceMidnight;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested)
        {
            var wait = RetryAfter;
            try
            {
                await using var scope = scopes.CreateAsyncScope();
                var today = DateOnly.FromDateTime(time.GetUtcNow().UtcDateTime);
                var opened = await SlotWindows.OpenAsync(scope.ServiceProvider.GetRequiredService<ThiyabiDb>(), today, stoppingToken);
                logger.LogInformation("Opened {Count} pickup windows", opened);
                wait = UntilNextRun(time.GetUtcNow());
            }
            catch (Exception e) when (!stoppingToken.IsCancellationRequested)
            {
                logger.LogError(e, "Pickup windows were not opened");
            }

            await Task.Delay(wait, time, stoppingToken);
        }
    }
}
