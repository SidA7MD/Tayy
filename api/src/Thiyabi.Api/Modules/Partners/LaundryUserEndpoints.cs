using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Drivers;
using Thiyabi.Api.Modules.SignIn;

namespace Thiyabi.Api.Modules.Partners;

/// <summary>Contract: LaundryUser.</summary>
public sealed record LaundrySignIn(Guid Id, string FullName, string Phone, bool MustChangePin);

/// <summary>Contract: StaffInput.</summary>
public sealed record StaffInput(string? FullName, string? Phone);

/// <summary>
/// listLaundryUsers and createLaundryUser: one sign-in for each person of a laundry, so the history says who counted. A
/// forgotten PIN is reset with resetPin, as for a driver.
/// </summary>
public static class LaundryUserEndpoints
{
    public static RouteGroupBuilder MapLaundryUsers(this RouteGroupBuilder adminApi)
    {
        var users = adminApi.MapGroup("/laundries/{laundryId:guid}/users");
        users.MapGet("", ListUsers).WithName("listLaundryUsers").RequirePermission(Permissions.PartnersManage);
        users.MapPost("", CreateUser).WithName("createLaundryUser").RequirePermission(Permissions.PartnersManage);
        return adminApi;
    }

    private static async Task<Results<Ok<List<LaundrySignIn>>, ProblemHttpResult>> ListUsers(
        Guid laundryId, ThiyabiDb db, CancellationToken cancellationToken)
    {
        if (!await db.Laundries.AnyAsync(l => l.Id == laundryId, cancellationToken))
        {
            return Missing();
        }

        // Without a PIN yet, as in the seed, the next one that is handed over must be changed too.
        return TypedResults.Ok(await db.LaundryUsers.AsNoTracking()
            .Where(u => u.LaundryId == laundryId && u.User.Status != "deleted")
            .OrderBy(u => u.User.FullName)
            .Select(u => new LaundrySignIn(
                u.UserId, u.User.FullName, u.User.Phone!, !db.Credentials.Any(c => c.UserId == u.UserId && !c.MustChange)))
            .ToListAsync(cancellationToken));
    }

    /// <summary>After the contract: a laundry without its date gets no sign-in.</summary>
    private static async Task<Results<Created<NewPin>, ProblemHttpResult>> CreateUser(
        Guid laundryId, StaffInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var laundry = await db.Laundries.AsNoTracking().Where(l => l.Id == laundryId).Select(l => new { l.ContractSignedOn })
            .SingleOrDefaultAsync(cancellationToken);
        if (laundry is null)
        {
            return Missing();
        }

        var errors = new Dictionary<string, string[]>();
        if (body.FullName?.Trim().Length is not (>= 1 and <= 120)) errors["fullName"] = ["length:1-120"];
        if (body.Phone is null || !CodeEndpoints.Phone().IsMatch(body.Phone)) errors["phone"] = ["mauritanian_phone"];
        if (laundry.ContractSignedOn is null) errors["contractSignedOn"] = ["required"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        var id = Guid.CreateVersion7(now);
        var pin = Pins.New();
        db.LaundryUsers.Add(new LaundryUser
        {
            UserId = id,
            LaundryId = laundryId,
            User = new User
            {
                Id = id,
                Kind = "laundry",
                FullName = body.FullName!.Trim(),
                Phone = body.Phone,
                Locale = "ar",
                Status = "active",
                CreatedAt = now.UtcDateTime,
                UpdatedAt = now.UtcDateTime,
            },
        });
        db.Credentials.Add(new Credential
        {
            UserId = id,
            SecretHash = Passwords.Hash(pin),
            MustChange = true,
            UpdatedAt = now.UtcDateTime,
        });
        Audit.Add(db, http, now, "laundry.user_created", "laundry", laundryId, null, new { userId = id });
        try
        {
            await db.SaveChangesAsync(cancellationToken);
        }
        catch (DbUpdateException e) when (e.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
        {
            return Invalid(new() { ["phone"] = ["taken"] });
        }

        return TypedResults.Created((string?)null, new NewPin(id, pin));
    }

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);

    private static ProblemHttpResult Missing() =>
        Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such laundry");
}
