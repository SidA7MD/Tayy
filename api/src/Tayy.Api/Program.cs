using Microsoft.EntityFrameworkCore;
using Tayy.Api.Infrastructure.Auth;
using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Errors;
using Tayy.Api.Infrastructure.Idempotency;
using Tayy.Api.Infrastructure.Storage;
using Tayy.Api.Infrastructure.Verify;
using Tayy.Api.Modules.Catalog;
using Tayy.Api.Modules.Customers;
using Tayy.Api.Modules.Drivers;
using Tayy.Api.Modules.Files;
using Tayy.Api.Modules.LaundryApp;
using Tayy.Api.Modules.Operations;
using Tayy.Api.Modules.Orders;
using Tayy.Api.Modules.Partners;
using Tayy.Api.Modules.Public;
using Tayy.Api.Modules.Rounds;
using Tayy.Api.Modules.Settings;
using Tayy.Api.Modules.SignIn;
using Tayy.Api.Modules.Slots;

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
builder.Services.AddTayyAuth(builder.Configuration, builder.Environment);
builder.Services.AddAdminAuth(builder.Configuration);
builder.Services.AddVerify(builder.Configuration, builder.Environment);
builder.Services.AddPhotoStorage(builder.Configuration, builder.Environment);
builder.Services.AddSignInLimits();
builder.Services.AddHealth();

// The worker is this same program with Run__Mode=worker: it adds the timed jobs. Run one copy of it.
if (builder.Configuration["Run:Mode"] == "worker")
{
    builder.Services.AddHostedService<OpenWindowsJob>();
    builder.Services.AddHostedService<LateAlertsJob>();
}

var app = builder.Build();

if (args is ["admin", ..])
{
    return await AdminCommand.RunAsync(args, app.Services);
}

app.UseTayyProblems();
app.UseAuthentication();
app.UseAuthorization();
app.UseAdminCsrf();
app.UseRateLimiter();
app.UseIdempotency();

app.MapHealth();
app.MapLocalPhotos();

var v1 = app.MapGroup("/v1");
v1.MapGroup("/public").MapZones().MapPublicConfig().MapCategories();
v1.MapGroup("/auth").MapSignInCodes().MapSessions().MapPins().MapAdminSignIn();
v1.MapGroup("/customer").RequireAuthorization(Auth.Apps.Customer).MapCustomerAccount().MapAddresses().MapSlots().MapQuotes().MapCustomerOrders().MapHome();
v1.MapFiles();
v1.MapGroup("/driver").RequireAuthorization(Auth.Apps.Driver).MapDriverAccount().MapRound().MapStops();
v1.MapGroup("/laundry").RequireAuthorization(Auth.Apps.Laundry).MapLaundryApp();
v1.MapGroup("/admin").RequireAuthorization(AdminAuth.Policy).MapAdminZones().MapAdminSlots().MapAdminCatalog().MapAdminOrders().MapDispatch().MapCorrections().MapAdminLaundries().MapLaundryUsers().MapAdminSettings().MapAdminDrivers().MapAdminRounds();

await app.RunAsync();
return 0;

/// <summary>Visible to the integration tests' WebApplicationFactory.</summary>
public partial class Program;
