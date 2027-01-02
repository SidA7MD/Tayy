using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Evening;

/// <summary>Contract: Arrival. The hour in which the driver should come.</summary>
public sealed record Arrival(DateTime From, DateTime To);

/// <summary>When the driver should be at each door: the order of the round, and a few minutes for each visit.</summary>
public static class Arrivals
{
    private static readonly TimeSpan HalfHour = TimeSpan.FromMinutes(30);

    /// <summary>
    /// The stops of a day in their order. A visit counts from the hour of the plan; once the driver is late, from now, so the
    /// hour that the customer reads moves with him.
    /// </summary>
    public static Dictionary<Guid, DateTime> Expected(
        EveningPlan? plan, DateOnly day, IEnumerable<(Guid Id, string Type, string Status)> stops, DateTimeOffset now)
    {
        var expected = new Dictionary<Guid, DateTime>();
        if (plan is null)
        {
            return expected;
        }

        var visit = TimeSpan.FromMinutes(plan.MinutesPerVisit);
        var started = now.UtcDateTime >= EveningPlan.On(day, plan.CollectFrom);
        var places = new Dictionary<string, int>();
        var ahead = 0;
        foreach (var (id, type, status) in stops)
        {
            if (status == "failed")
            {
                continue;
            }

            var waiting = status is "pending" or "en_route" or "arrived";
            var start = EveningPlan.On(day, type switch
            {
                StopType.Pickup => plan.CollectFrom,
                StopType.Delivery => plan.DeliverFrom,
                _ => plan.CollectUntil,
            });
            var place = places.GetValueOrDefault(type);
            if (!OneVisit(type))
            {
                places[type] = place + 1;
                start += place * visit;
            }

            if (!waiting)
            {
                continue;
            }

            var soonest = now.UtcDateTime + (ahead * visit);
            expected[id] = started && soonest > start ? soonest : start;
            if (!OneVisit(type))
            {
                ahead++;
            }
        }

        return expected;

        // All the bags of a laundry are one visit, at its hour.
        static bool OneVisit(string type) => Rounds.Rounds.AtLaundry(type);
    }

    /// <summary>"Between 20:30 and 21:30".</summary>
    public static Arrival Around(DateTime expected)
    {
        var from = new DateTime(expected.Ticks - (expected.Ticks % HalfHour.Ticks), DateTimeKind.Utc);
        return new Arrival(from, from + (2 * HalfHour));
    }

    /// <summary>
    /// For the customers of these orders, on the evening itself and once booking has closed: before that the round still changes.
    /// An order that is not in a round of today has none.
    /// </summary>
    public static async Task<Dictionary<Guid, Arrival>> OfAsync(
        ThiyabiDb db, EveningPlan? plan, IReadOnlyCollection<Guid> orderIds, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var today = RoundPlanner.Today(now);
        var arrivals = new Dictionary<Guid, Arrival>();
        if (plan is null || orderIds.Count == 0 || now.UtcDateTime < EveningPlan.On(today, plan.BookUntil))
        {
            return arrivals;
        }

        var mine = await Waiting(db.Stops).AsNoTracking()
            .Where(s => orderIds.Contains(s.OrderId) && s.Day <= today && !s.Order.OnHold
                && (s.Type == StopType.Pickup || s.Type == StopType.Delivery))
            .Select(s => new { s.Id, s.OrderId, s.DriverId })
            .ToListAsync(cancellationToken);
        foreach (var round in mine.GroupBy(s => s.DriverId))
        {
            var stops = await Rounds.Rounds.StopsOf(db, round.Key, today, today).AsNoTracking()
                .Select(s => new { s.Id, s.Type, s.Status }).ToListAsync(cancellationToken);
            var expected = Expected(plan, today, stops.Select(s => (s.Id, s.Type, s.Status)), now);
            foreach (var stop in round)
            {
                if (expected.TryGetValue(stop.Id, out var at))
                {
                    arrivals[stop.OrderId] = Around(at);
                }
            }
        }

        return arrivals;
    }

    private static IQueryable<Stop> Waiting(IQueryable<Stop> stops) =>
        stops.Where(s => s.Status == "pending" || s.Status == "en_route" || s.Status == "arrived");
}
