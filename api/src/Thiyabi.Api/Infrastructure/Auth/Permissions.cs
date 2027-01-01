namespace Thiyabi.Api.Infrastructure.Auth;

/// <summary>
/// Each admin operation checks one permission; a role is a list of them (docs/02-product.md, "Who may do what").
/// The check is on the operation, never in the page.
/// </summary>
public static class Permissions
{
    public const string OrdersRead = "orders.read";
    public const string CustomersRead = "customers.read";
    public const string OrdersCreate = "orders.create";
    public const string OrdersDispatch = "orders.dispatch";
    public const string OrdersCancel = "orders.cancel";
    public const string OrdersCancelBeforePickup = "orders.cancel_before_pickup";
    public const string OrdersCorrect = "orders.correct";
    public const string PricesManage = "prices.manage";
    public const string OrdersAdjustPrice = "orders.adjust_price";
    public const string FinanceConfirm = "finance.confirm";
    public const string ComplaintsAnswer = "complaints.answer";
    public const string MessagesSend = "messages.send";
    public const string PartnersManage = "partners.manage";
    public const string TeamManage = "team.manage";
    public const string SettingsManage = "settings.manage";

    /// <summary>Names the one permission an admin operation needs. Without it: 403 forbidden.</summary>
    public static TBuilder RequirePermission<TBuilder>(this TBuilder builder, string permission)
        where TBuilder : IEndpointConventionBuilder =>
        builder.RequireAuthorization(policy => policy
            .AddAuthenticationSchemes(AdminAuth.Scheme)
            .RequireClaim("permission", permission));

    private static readonly string[] Everyone = [OrdersRead, CustomersRead];

    public static readonly IReadOnlyDictionary<string, string[]> OfRole = new Dictionary<string, string[]>
    {
        ["owner"] =
        [
            .. Everyone, OrdersCreate, OrdersDispatch, OrdersCancel, OrdersCancelBeforePickup, OrdersCorrect, PricesManage,
            OrdersAdjustPrice, FinanceConfirm, ComplaintsAnswer, MessagesSend, PartnersManage, TeamManage, SettingsManage,
        ],
        ["dispatcher"] =
        [
            .. Everyone, OrdersCreate, OrdersDispatch, OrdersCancel, OrdersCancelBeforePickup, OrdersCorrect, ComplaintsAnswer,
            PartnersManage,
        ],
        ["support"] = [.. Everyone, OrdersCreate, OrdersCancelBeforePickup, ComplaintsAnswer, MessagesSend],
        ["finance"] = [.. Everyone, OrdersAdjustPrice, FinanceConfirm],
    };
}
