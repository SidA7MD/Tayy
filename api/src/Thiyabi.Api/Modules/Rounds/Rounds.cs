using System.Buffers.Binary;
using System.Security.Cryptography;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Drivers;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Domain;
using Row = Thiyabi.Api.Infrastructure.Database.Entities.Stop;

namespace Thiyabi.Api.Modules.Rounds;

/// <summary>Contract: StopSummary.</summary>
public sealed record StopSummary(
    Guid Id, string Type, string Status, int Position, string Title, Name? Zone, DateTime? From, DateTime? To, string OrderCode, int Bags);

/// <summary>Contract: Round.</summary>
public sealed record Round(DateOnly Day, int Remaining, int Done, int CashOnHand, List<StopSummary> Stops, int Version);

/// <summary>Contract: Stop. Everything needed at the door, and never the laundry's price or the margin.</summary>
public sealed record StopDetails(
    Guid Id, string Type, string Status, Guid OrderId, string OrderCode, Contact Contact, string Line, string? Note, MapPoint Location,
    DateTime? From, DateTime? To, List<string> BagLetters, int ExpectedBags, int? Pieces, bool CodeRequired, DateTime? LaundryDueAt,
    int? AmountDue, string? PaymentMethod);

/// <summary>Contract: StopResult.</summary>
public sealed record StopResult(StopDetails Stop, int CashOnHand, int Remaining, Guid? NextStopId);

/// <summary>Reads the day of a driver.</summary>
public static class Rounds
{
    private static readonly List<string> Waiting = ["pending", "en_route", "arrived"];

    /// <summary>
    /// The stops of one day in their order. Today's round starts with what is left of the days before: bags and customers
    /// do not disappear at midnight. Cancelled stops are gone.
    /// </summary>
    private static IQueryable<Row> StopsOf(ThiyabiDb db, Guid driverId, DateOnly day, DateOnly today) =>
        db.Stops.Where(s => s.DriverId == driverId && s.Status != "cancelled"
                && (s.Day == day || (day == today && s.Day < today && Waiting.Contains(s.Status))))
            .OrderBy(s => s.Day).ThenBy(s => s.Position).ThenBy(s => s.Id);

    public static async Task<Round> ReadAsync(
        ThiyabiDb db, Guid driverId, DateOnly day, string language, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var rows = await StopsOf(db, driverId, day, RoundPlanner.Today(now)).AsNoTracking()
            .Select(s => new
            {
                s.Id,
                s.Type,
                s.Status,
                s.Order.ContactName,
                LaundryAr = s.Order.Laundry == null ? "" : s.Order.Laundry.NameAr,
                LaundryFr = s.Order.Laundry == null ? "" : s.Order.Laundry.NameFr,
                ZoneAr = s.Order.Zone.NameAr,
                ZoneFr = s.Order.Zone.NameFr,
                s.WindowFrom,
                s.WindowTo,
                s.Order.Code,
                s.Order.DeclaredBags,
                Sealed = s.Order.OrderBags.Count,
            })
            .ToListAsync(cancellationToken);
        var stops = rows.Select((s, i) => AtLaundry(s.Type)
            ? new StopSummary(s.Id, s.Type, s.Status, i + 1, language == "fr" ? s.LaundryFr : s.LaundryAr, null, s.WindowFrom, s.WindowTo,
                s.Code!, s.Sealed == 0 ? s.DeclaredBags : s.Sealed)
            : new StopSummary(s.Id, s.Type, s.Status, i + 1, s.ContactName, new Name(s.ZoneAr, s.ZoneFr), s.WindowFrom, s.WindowTo,
                s.Code!, s.Sealed == 0 ? s.DeclaredBags : s.Sealed)).ToList();
        return new Round(
            day, stops.Count(s => Waiting.Contains(s.Status)), stops.Count(s => s.Status is "done" or "handed_over"),
            await DriverCash.ToHandOverAsync(db, driverId, cancellationToken), stops, VersionOf(stops.Select(s => s.Id)));
    }

    /// <summary>A number that changes when the stops or their order change, so two people who reorder do not undo each other.</summary>
    public static int VersionOf(IEnumerable<Guid> stops) =>
        BinaryPrimitives.ReadInt32BigEndian(SHA256.HashData([.. stops.SelectMany(id => id.ToByteArray())])) & int.MaxValue;

    public static async Task<StopDetails> StopAsync(ThiyabiDb db, Guid stopId, string language, CancellationToken cancellationToken)
    {
        var s = await db.Stops.AsNoTracking().AsSplitQuery()
            .Include(x => x.Order).ThenInclude(o => o.Laundry)
            .Include(x => x.Order).ThenInclude(o => o.OrderBags)
            .Include(x => x.Order).ThenInclude(o => o.OrderItems)
            .Include(x => x.Order).ThenInclude(o => o.Payments)
            .SingleAsync(x => x.Id == stopId, cancellationToken);
        var order = s.Order;
        var letters = order.OrderBags.Select(b => b.Letter.ToString()).Order(StringComparer.Ordinal).ToList();
        var counted = order.OrderItems.Where(i => i.Kind == "counted").ToList();
        var laundry = AtLaundry(s.Type) ? order.Laundry : null;
        var delivery = s.Type == StopType.Delivery;
        return new StopDetails(
            s.Id, s.Type, s.Status, order.Id, order.Code!,
            laundry is not null
                ? new Contact(language == "fr" ? laundry.NameFr : laundry.NameAr, laundry.Phone)
                : new Contact(order.ContactName, Waiting.Contains(s.Status) ? order.ContactPhone : null), // privacy: gone once finished
            laundry?.AddressLine ?? order.AddressLine, laundry is null ? order.DriverNote : null,
            laundry is not null ? new MapPoint(laundry.Location.Y, laundry.Location.X) : new MapPoint(order.Location.Y, order.Location.X),
            s.WindowFrom, s.WindowTo, letters, letters.Count == 0 ? order.DeclaredBags : letters.Count,
            counted.Count == 0 ? null : counted.Sum(i => i.Quantity), s.Type is StopType.Pickup or StopType.Collect,
            s.Type == StopType.Dropoff ? order.LaundryDueAt : null, delivery ? DueOf(order) : null, delivery ? order.PaymentMethod : null);
    }

    /// <summary>What is left to pay, 0 when it was paid in the app. Needs the order's payments. Null before the count.</summary>
    public static int? DueOf(Infrastructure.Database.Entities.Order order) =>
        order.ItemsTotal is { } items
            ? Math.Max(0, checked(items + order.DeliveryFee - order.Discount + order.Adjustment)
                - order.Payments.Where(p => p.Status is "confirmed" or "pending").Sum(p => p.Amount))
            : null;

    /// <summary>The stop after an action, the new totals and the stop to open next.</summary>
    public static async Task<StopResult> ResultAsync(
        ThiyabiDb db, Row stop, string language, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var today = RoundPlanner.Today(now);
        var waiting = await StopsOf(db, stop.DriverId, today, today).AsNoTracking()
            .Where(s => Waiting.Contains(s.Status)).Select(s => s.Id).ToListAsync(cancellationToken);
        return new StopResult(
            await StopAsync(db, stop.Id, language, cancellationToken), await DriverCash.ToHandOverAsync(db, stop.DriverId, cancellationToken),
            waiting.Count, waiting.Where(id => id != stop.Id).Select(id => (Guid?)id).FirstOrDefault());
    }

    public static bool AtLaundry(string type) => type is StopType.Dropoff or StopType.Collect;

    /// <summary>The names of the laundries: French when the caller reads French, else Arabic.</summary>
    public static string LanguageOf(HttpRequest request, string otherwise = "ar") =>
        request.Headers.AcceptLanguage.ToString() is { Length: >= 2 } asked
            ? asked.StartsWith("fr", StringComparison.OrdinalIgnoreCase) ? "fr" : asked.StartsWith("ar", StringComparison.OrdinalIgnoreCase) ? "ar" : otherwise
            : otherwise;
}
