using System.Diagnostics;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Thiyabi.Api.Infrastructure.Errors;

/// <summary>
/// Every error leaves the API in one shape (docs/03-api.md, "Errors, retries and conflicts"):
/// type, title, status, code and traceId. Handlers refuse with <see cref="Refuse"/>; anything else
/// (an unknown path, a crash) gets a code from its status here.
/// </summary>
public static class Problems
{
    public const string TypePrefix = "https://api.thiyabi.mr/errors/";

    /// <summary>
    /// A business refusal: a code from <see cref="ErrorCodes"/> and an English title for the logs.
    /// For validation_failed, <paramref name="errors"/> lists the codes of each wrong field.
    /// </summary>
    public static ProblemHttpResult Refuse(int status, string code, string title, IDictionary<string, string[]>? errors = null)
    {
        var extensions = new Dictionary<string, object?> { ["code"] = code };
        if (errors is not null)
        {
            extensions["errors"] = errors;
        }

        return TypedResults.Problem(statusCode: status, title: title, extensions: extensions);
    }

    public static IServiceCollection AddThiyabiProblems(this IServiceCollection services) =>
        services.AddProblemDetails(options => options.CustomizeProblemDetails = context =>
        {
            var problem = context.ProblemDetails;
            var status = problem.Status ?? context.HttpContext.Response.StatusCode;
            var code = problem.Extensions.TryGetValue("code", out var given) && given is string text ? text : CodeFor(status);

            problem.Status = status;
            problem.Type = TypePrefix + code;
            problem.Extensions["code"] = code;
            problem.Extensions["traceId"] = Activity.Current?.TraceId.ToString() ?? context.HttpContext.TraceIdentifier;
            if (status >= 500)
            {
                problem.Detail = null; // a crash never tells the caller more than internal_error
            }
        });

    public static WebApplication UseThiyabiProblems(this WebApplication app)
    {
        app.UseExceptionHandler();  // an exception becomes 500 internal_error, logged with its trace id
        app.UseStatusCodePages();   // an empty 404 or 405 becomes a problem too
        return app;
    }

    private static string CodeFor(int status) => status switch
    {
        StatusCodes.Status401Unauthorized => ErrorCodes.Unauthenticated,
        StatusCodes.Status403Forbidden => ErrorCodes.Forbidden,
        StatusCodes.Status404NotFound or StatusCodes.Status405MethodNotAllowed => ErrorCodes.NotFound,
        StatusCodes.Status412PreconditionFailed => ErrorCodes.VersionConflict,
        StatusCodes.Status429TooManyRequests => ErrorCodes.RateLimited,
        >= 500 => ErrorCodes.InternalError,
        _ => ErrorCodes.ValidationFailed,
    };
}
