using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Bankily;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Infrastructure.Storage;
using Thiyabi.Api.Infrastructure.Verify;
using Thiyabi.Api.Modules.Catalog;
using Thiyabi.Api.Modules.Customers;
using Thiyabi.Api.Modules.Drivers;
using Thiyabi.Api.Modules.Evening;
using Thiyabi.Api.Modules.Files;
using Thiyabi.Api.Modules.Finance;
using Thiyabi.Api.Modules.LaundryApp;
using Thiyabi.Api.Modules.Operations;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Api.Modules.Partners;
using Thiyabi.Api.Modules.Public;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Api.Modules.SignIn;
using Thiyabi.Api.Modules.Slots;

var builder = WebApplication.CreateBuilder(args);

// Every log line of a request carries its trace id, the one a problem shows as traceId.
builder.Logging.Configure(options => options.ActivityTrackingOptions = ActivityTrackingOptions.TraceId | ActivityTrackingOptions.SpanId);
if (!builder.Environment.IsDevelopment())
{
    builder.Logging.ClearProviders().AddJsonConsole(options => options.IncludeScopes = true);
}

builder.Services.AddDbContext<ThiyabiDb>((services, options) => options.UseNpgsql(
    services.GetRequiredService<IConfiguration>().GetConnectionString("Main"),
    npgsql => npgsql.UseNetTopologySuite()));
builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddThiyabiProblems();
builder.Services.AddThiyabiAuth(builder.Configuration, builder.Environment);
builder.Services.AddAdminAuth(builder.Configuration);
builder.Services.AddVerify(builder.Configuration, builder.Environment);
builder.Services.AddBankily(builder.Configuration, builder.Environment);
builder.Services.AddPhotoStorage(builder.Configuration, builder.Environment);
builder.Services.AddSignInLimits();
builder.Services.AddHealth();

// The worker is this same program with Run__Mode=worker: it adds the timed jobs. Run one copy of it.
if (builder.Configuration["Run:Mode"] == "worker")
{
    builder.Services.AddHostedService<OpenWindowsJob>();
    builder.Services.AddHostedService<LateAlertsJob>();
    builder.Services.AddHostedService<EveningJob>();
    builder.Services.AddHostedService<BankilyCheckJob>();
    builder.Services.AddHostedService<MoneyCheckJob>();
}

var app = builder.Build();

if (args is ["admin", ..])
{
    return await AdminCommand.RunAsync(args, app.Services);
}

app.UseThiyabiProblems();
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
v1.MapGroup("/customer").RequireAuthorization(Auth.Apps.Customer).MapCustomerAccount().MapAddresses().MapSlots().MapQuotes().MapCustomerOrders().MapBankilyPayments().MapHome();
v1.MapFiles();
v1.MapGroup("/driver").RequireAuthorization(Auth.Apps.Driver).MapDriverAccount().MapRound().MapStops().MapDriverCash().MapDriverHistory();
v1.MapGroup("/laundry").RequireAuthorization(Auth.Apps.Laundry).MapLaundryApp().MapLaundryMoney();
v1.MapGroup("/admin").RequireAuthorization(AdminAuth.Policy).MapAdminZones().MapAdminSlots().MapEveningPlan().MapEvening().MapAdminCatalog().MapAdminOrders().MapDispatch().MapCorrections().MapAdminLaundries().MapLaundryUsers().MapAdminSettings().MapAdminDrivers().MapAdminRounds().MapFinance().MapHandovers().MapPayouts().MapPayments();

await app.RunAsync();
return 0;

/// <summary>Visible to the integration tests' WebApplicationFactory.</summary>
public partial class Program;
