using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Api.Modules.Slots;
using Thiyabi.Domain;

namespace Thiyabi.Api.Modules.Customers;

/// <summary>Contract: Home.</summary>
public sealed record Home(
    string FirstName, Address? DefaultAddress, Slot? NextSlot, List<Category> Categories, List<OrderSummary> ActiveOrders, int UnreadNotifications);

/// <summary>getHome: everything the first screen shows, in one call.</summary>
public static class HomeEndpoints
{
    public static RouteGroupBuilder MapHome(this RouteGroupBuilder customerApi)
    {
        customerApi.MapGet("/home", GetHome).WithName("getHome");
        return customerApi;
    }

    private static async Task<Results<Ok<Home>, ProblemHttpResult>> GetHome(
        ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var customerId = Sessions.UserId(user);
        var fullName = await db.Users.Where(u => u.Id == customerId && u.Kind == ActorKind.Customer && u.Status == "active")
            .Select(u => u.FullName).SingleOrDefaultAsync(cancellationToken);
        if (fullName is null)
        {
            return Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.Unauthenticated, "Account not active");
        }

        var now = time.GetUtcNow();
        var at = now.UtcDateTime;
        var settings = await SettingValues.LoadAsync(db, cancellationToken);
        var end = DateOnly.FromDateTime(at).AddDays(settings.Read("bookingDays", ConfigEndpoints.DefaultBookingDays));
        var next = await db.Slots.AsNoTracking()
            .Where(s => s.BookableUntil > at && !s.IsClosed && s.Reserved < s.Capacity && s.Day < end)
            .OrderBy(s => s.StartsAt)
            .FirstOrDefaultAsync(cancellationToken);
        var prices = await PriceList.InForceAsync(db, now, cancellationToken);
        return TypedResults.Ok(new Home(
            fullName.Split(' ', 2)[0],
            await AddressEndpoints.Mine(db, customerId).AsNoTracking().Where(a => a.IsDefault)
                .Select(AddressEndpoints.ToContract).SingleOrDefaultAsync(cancellationToken),
            next is null ? null : new Slot(next.Id, next.StartsAt, next.EndsAt, "open", next.ReturnDueAt),
            prices.ForCustomers(),
            await CustomerOrders.Summaries(CustomerOrders.Open(db.Orders.AsNoTracking().Where(o => o.CustomerId == customerId))
                .OrderByDescending(o => o.Number)).ToListAsync(cancellationToken),
            await db.Notifications.CountAsync(n => n.UserId == customerId && n.ReadAt == null, cancellationToken)));
    }
}
