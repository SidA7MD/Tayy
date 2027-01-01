namespace Thiyabi.Domain;

/// <summary>The ten states of an order, spelled as the contract and the database spell them.</summary>
public static class OrderStatus
{
    public const string Placed = "placed";
    public const string Dispatched = "dispatched";
    public const string PickupEnRoute = "pickup_en_route";
    public const string PickedUp = "picked_up";
    public const string AtLaundry = "at_laundry";
    public const string Washing = "washing";
    public const string Ready = "ready";
    public const string OutForDelivery = "out_for_delivery";
    public const string Delivered = "delivered";
    public const string Cancelled = "cancelled";

    public static readonly IReadOnlyList<string> All =
        [Placed, Dispatched, PickupEnRoute, PickedUp, AtLaundry, Washing, Ready, OutForDelivery, Delivered, Cancelled];

    private static readonly List<string> MainPath = [.. All.Where(s => s != Cancelled)];

    /// <summary>Whether an order in this state has reached the mark. A cancelled one has reached nothing.</summary>
    public static bool IsAtLeast(string status, string mark) =>
        MainPath.IndexOf(status) is var reached and >= 0 && reached >= MainPath.IndexOf(mark);
}

/// <summary>Who moves an order, spelled as order_events.actor_kind.</summary>
public static class ActorKind
{
    public const string Customer = "customer";
    public const string Driver = "driver";
    public const string Laundry = "laundry";
    public const string Admin = "admin";
}

/// <summary>
/// Every move an order may make and who may make it (docs/02-product.md, "Life of an order").
/// A move that is not in this list is refused with invalid_transition.
/// </summary>
public static class OrderFlow
{
    private static readonly Dictionary<(string From, string To), string[]> Moves = new()
    {
        // The main path: each state has one person who can move it on.
        [(OrderStatus.Placed, OrderStatus.Dispatched)] = [ActorKind.Admin],
        [(OrderStatus.Dispatched, OrderStatus.PickupEnRoute)] = [ActorKind.Driver],
        [(OrderStatus.PickupEnRoute, OrderStatus.PickedUp)] = [ActorKind.Driver],
        [(OrderStatus.PickedUp, OrderStatus.AtLaundry)] = [ActorKind.Laundry],
        [(OrderStatus.AtLaundry, OrderStatus.Washing)] = [ActorKind.Laundry],
        [(OrderStatus.Washing, OrderStatus.Ready)] = [ActorKind.Laundry],
        [(OrderStatus.Ready, OrderStatus.OutForDelivery)] = [ActorKind.Driver],
        [(OrderStatus.OutForDelivery, OrderStatus.Delivered)] = [ActorKind.Driver],

        // Another laundry or driver, before the driver sets off.
        [(OrderStatus.Dispatched, OrderStatus.Dispatched)] = [ActorKind.Admin],

        // Nobody answered.
        [(OrderStatus.PickupEnRoute, OrderStatus.Dispatched)] = [ActorKind.Driver, ActorKind.Admin],
        [(OrderStatus.OutForDelivery, OrderStatus.Ready)] = [ActorKind.Driver, ActorKind.Admin],

        // Free for the customer until the driver sets off; after that, only you.
        [(OrderStatus.Placed, OrderStatus.Cancelled)] = [ActorKind.Customer, ActorKind.Admin],
        [(OrderStatus.Dispatched, OrderStatus.Cancelled)] = [ActorKind.Customer, ActorKind.Admin],
        [(OrderStatus.PickupEnRoute, OrderStatus.Cancelled)] = [ActorKind.Admin],
    };

    /// <summary>Window, address, note and way to pay may change until the driver sets off. On hold, only by the admin.</summary>
    public static bool AllowsChange(string status, string actorKind, bool onHold = false) =>
        status is OrderStatus.Placed or OrderStatus.Dispatched
        && (actorKind == ActorKind.Admin || (actorKind == ActorKind.Customer && !onHold));

    /// <summary>An order on hold waits where it is: until it is released, only the admin moves it.</summary>
    public static bool Allows(string from, string to, string actorKind, bool onHold = false) =>
        Moves.TryGetValue((from, to), out var actors) && actors.Contains(actorKind) && (!onHold || actorKind == ActorKind.Admin);
}
