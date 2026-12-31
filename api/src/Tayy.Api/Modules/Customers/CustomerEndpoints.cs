using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Auth;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Errors;
using Tayy.Api.Modules.Public;

namespace Tayy.Api.Modules.Customers;

/// <summary>Contract: Customer, the signed-in customer.</summary>
public sealed record Customer(Guid Id, string FullName, string Phone, Zone Zone, string Locale, bool PushOrders, bool PushOffers);

/// <summary>getCustomer. Under /v1/customer, which only a customer token opens.</summary>
public static class CustomerEndpoints
{
    public static RouteGroupBuilder MapCustomerAccount(this RouteGroupBuilder customerApi)
    {
        customerApi.MapGet("/me", GetCustomer).WithName("getCustomer");
        return customerApi;
    }

    private static async Task<Results<Ok<Customer>, ProblemHttpResult>> GetCustomer(
        ClaimsPrincipal user, TayyDb db, CancellationToken cancellationToken)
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
