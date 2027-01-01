using Thiyabi.Domain;

namespace Thiyabi.UnitTests;

public sealed class OrderFlowTests
{
    // Written out again on purpose, from docs/02-product.md: a slip in OrderFlow does not repeat itself here.
    private static readonly HashSet<string> Allowed =
    [
        "placed>dispatched admin",
        "dispatched>pickup_en_route driver",
        "pickup_en_route>picked_up driver",
        "picked_up>at_laundry laundry",
        "at_laundry>washing laundry",
        "washing>ready laundry",
        "ready>out_for_delivery driver",
        "out_for_delivery>delivered driver",
        "dispatched>dispatched admin",
        "pickup_en_route>dispatched driver",
        "pickup_en_route>dispatched admin",
        "out_for_delivery>ready driver",
        "out_for_delivery>ready admin",
        "placed>cancelled customer",
        "placed>cancelled admin",
        "dispatched>cancelled customer",
        "dispatched>cancelled admin",
        "pickup_en_route>cancelled admin",
    ];

    [Fact]
    public void Every_listed_move_works_and_every_other_move_is_refused()
    {
        string[] actors = [ActorKind.Customer, ActorKind.Driver, ActorKind.Laundry, ActorKind.Admin];
        var found =
            from start in OrderStatus.All
            from end in OrderStatus.All
            from actor in actors
            where OrderFlow.Allows(start, end, actor)
            select $"{start}>{end} {actor}";

        Assert.Equal(Allowed.Order(StringComparer.Ordinal), found.Order(StringComparer.Ordinal));
    }

    [Fact]
    public void An_order_on_hold_moves_only_by_the_admin()
    {
        Assert.False(OrderFlow.Allows(OrderStatus.PickedUp, OrderStatus.AtLaundry, ActorKind.Laundry, onHold: true));
        Assert.False(OrderFlow.Allows(OrderStatus.Placed, OrderStatus.Cancelled, ActorKind.Customer, onHold: true));
        Assert.True(OrderFlow.Allows(OrderStatus.Placed, OrderStatus.Cancelled, ActorKind.Admin, onHold: true));
    }

    [Theory]
    [InlineData("washing", "picked_up", true)]
    [InlineData("washing", "washing", true)]
    [InlineData("washing", "ready", false)]
    [InlineData("cancelled", "placed", false)]
    public void The_main_path_has_an_order(string status, string mark, bool reached) =>
        Assert.Equal(reached, OrderStatus.IsAtLeast(status, mark));

    [Fact]
    public void An_order_changes_only_until_the_driver_sets_off()
    {
        Assert.Equal(["placed", "dispatched"], OrderStatus.All.Where(s => OrderFlow.AllowsChange(s, ActorKind.Customer)));
        Assert.Equal(["placed", "dispatched"], OrderStatus.All.Where(s => OrderFlow.AllowsChange(s, ActorKind.Admin, onHold: true)));
        Assert.False(OrderFlow.AllowsChange(OrderStatus.Placed, ActorKind.Customer, onHold: true));
        Assert.False(OrderFlow.AllowsChange(OrderStatus.Placed, ActorKind.Driver));
    }

    [Fact]
    public void An_unknown_state_or_person_moves_nothing()
    {
        Assert.False(OrderFlow.Allows("lost", OrderStatus.Placed, ActorKind.Admin));
        Assert.False(OrderFlow.Allows(OrderStatus.Placed, OrderStatus.Dispatched, "stranger"));
    }
}
