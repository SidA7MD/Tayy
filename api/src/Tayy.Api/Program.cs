using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Errors;
using Tayy.Api.Infrastructure.Idempotency;
using Tayy.Api.Modules.Operations;

var builder = WebApplication.CreateBuilder(args);

// Every log line of a request carries its trace id, the one a problem shows as traceId.
builder.Logging.Configure(options => options.ActivityTrackingOptions = ActivityTrackingOptions.TraceId | ActivityTrackingOptions.SpanId);
if (!builder.Environment.IsDevelopment())
{
    builder.Logging.ClearProviders().AddJsonConsole(options => options.IncludeScopes = true);
}

builder.Services.AddDbContext<TayyDb>((services, options) => options.UseNpgsql(
    services.GetRequiredService<IConfiguration>().GetConnectionString("Main"),
    npgsql => npgsql.UseNetTopologySuite()));
builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddTayyProblems();
builder.Services.AddHealth();

var app = builder.Build();

app.UseTayyProblems();
app.UseIdempotency(); // sign-in, when it comes, goes before this line
app.MapHealth();

app.Run();

/// <summary>Visible to the integration tests' WebApplicationFactory.</summary>
public partial class Program;
