using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Errors;

namespace Thiyabi.Api.Modules.SignIn;

public sealed record Refresh(string? RefreshToken);

/// <summary>refreshTokens and logout, for the customer, driver and laundry apps alike.</summary>
public static class SessionEndpoints
{
    public static RouteGroupBuilder MapSessions(this RouteGroupBuilder auth)
    {
        auth.MapPost("/refresh", RefreshTokens).WithName("refreshTokens").RequireRateLimiting(CodeEndpoints.RateLimit);
        auth.MapPost("/logout", Logout).WithName("logout").RequireAuthorization();
        return auth;
    }

    private static async Task<Results<Ok<Tokens>, ProblemHttpResult>> RefreshTokens(
        Refresh body, HttpContext http, Sessions sessions, CancellationToken cancellationToken)
    {
        if (string.IsNullOrEmpty(body.RefreshToken))
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong",
                new Dictionary<string, string[]> { ["refreshToken"] = ["required"] });
        }

        var (result, tokens) = await sessions.RenewAsync(body.RefreshToken, http.Connection.RemoteIpAddress, cancellationToken);
        return result switch
        {
            Sessions.Renewal.Renewed => TypedResults.Ok(tokens!),
            Sessions.Renewal.Reused => Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.RefreshReused,
                "Refresh token used twice: this device is signed out"),
            _ => Problems.Refuse(StatusCodes.Status401Unauthorized, ErrorCodes.Unauthenticated, "Sign in again"),
        };
    }

    // Removing the device's push token comes with devices themselves, in phase 6 (registerDevice).
    private static async Task<NoContent> Logout(ClaimsPrincipal user, Sessions sessions, CancellationToken cancellationToken)
    {
        await sessions.EndAsync(Guid.Parse(user.FindFirstValue("sid")!), cancellationToken);
        return TypedResults.NoContent();
    }
}
