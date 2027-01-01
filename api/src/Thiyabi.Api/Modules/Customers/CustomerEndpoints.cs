using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Public;

namespace Thiyabi.Api.Modules.Customers;

/// <summary>Contract: Customer, the signed-in customer.</summary>
public sealed record Customer(Guid Id, string FullName, string Phone, Zone Zone, string Locale, bool PushOrders, bool PushOffers);

/// <summary>Contract: CustomerUpdate. Only what changes is sent.</summary>
public sealed record CustomerUpdate(string? FullName, Guid? ZoneId, string? Locale, bool? PushOrders, bool? PushOffers);

/// <summary>getCustomer and updateCustomer. Under /v1/customer, which only a customer token opens.</summary>
public static class CustomerEndpoints
{
    public static RouteGroupBuilder MapCustomerAccount(this RouteGroupBuilder customerApi)
    {
        customerApi.MapGet("/me", GetCustomer).WithName("getCustomer");
        customerApi.MapPatch("/me", UpdateCustomer).WithName("updateCustomer");
        return customerApi;
    }

    private static async Task<Results<Ok<Customer>, ProblemHttpResult>> UpdateCustomer(
        CustomerUpdate body, ClaimsPrincipal user, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        var fullName = body.FullName?.Trim();
        if (body.FullName is not null && (fullName!.Length is 0 or > 120)) errors["fullName"] = ["length:1-120"];
        if (body.Locale is not (null or "ar" or "fr")) errors["locale"] = ["one_of:ar,fr"];
        if (body.ZoneId is { } zoneId && !await db.Zones.AnyAsync(z => z.Id == zoneId, cancellationToken)) errors["zoneId"] = ["unknown"];
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        var id = Sessions.UserId(user);
        var account = await db.Users.SingleOrDefaultAsync(u => u.Id == id && u.Kind == "customer" && u.Status == "active", cancellationToken);
        var profile = await db.CustomerProfiles.SingleOrDefaultAsync(p => p.UserId == id, cancellationToken);
        if (account is null || profile is null)
        {
            return Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.Unauthenticated, "Account not active");
        }

        if (fullName is not null) account.FullName = fullName;
        if (body.Locale is not null) account.Locale = body.Locale;
        if (body.ZoneId is not null) profile.ZoneId = body.ZoneId;
        if (body.PushOrders is { } pushOrders) profile.PushOrders = pushOrders;
        if (body.PushOffers is { } pushOffers) profile.PushOffers = pushOffers;
        account.UpdatedAt = time.GetUtcNow().UtcDateTime;
        await db.SaveChangesAsync(cancellationToken);

        return await GetCustomer(user, db, cancellationToken);
    }

    private static async Task<Results<Ok<Customer>, ProblemHttpResult>> GetCustomer(
        ClaimsPrincipal user, ThiyabiDb db, CancellationToken cancellationToken)
    {
        var id = Sessions.UserId(user);
        var customer = await db.Users.AsNoTracking()
            .Where(u => u.Id == id && u.Kind == "customer" && u.Status == "active")
            .Join(db.CustomerProfiles, u => u.Id, p => p.UserId, (u, p) => new { u, p })
            .Join(db.Zones, x => x.p.ZoneId, z => z.Id, (x, z) => new Customer(
                x.u.Id, x.u.FullName, x.u.Phone!, new Zone(z.Id, z.Code, new Name(z.NameAr, z.NameFr), z.IsOpen),
                x.u.Locale, x.p.PushOrders, x.p.PushOffers))
            .SingleOrDefaultAsync(cancellationToken);

        // A valid token for an account that was blocked or deleted since: sign in again.
        return customer is null
            ? Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.Unauthenticated, "Account not active")
            : TypedResults.Ok(customer);
    }
}
