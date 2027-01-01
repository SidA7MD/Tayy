using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Domain;
using OrderEvent = Thiyabi.Api.Infrastructure.Database.Entities.OrderEvent;

namespace Thiyabi.IntegrationTests;

public sealed class OrderMovesTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly Actor Owner = new(ActorKind.Admin, Guid.Parse("01970000-0000-7000-8000-000000000001"));
    private static readonly Actor Driver = new(ActorKind.Driver, ApiFixture.SidiBrahim);
    private static readonly Actor Laundry = new(ActorKind.Laundry, Guid.Parse("01970000-0000-7000-8000-000000000021"));

    [Fact]
    public async Task A_move_changes_the_state_its_time_and_adds_one_line_of_history()
    {
        var id = await Seeded("TY-2468", OrderStatus.Ready);
        var before = (await History(id)).Count;

        Assert.True(await Move(id, OrderStatus.OutForDelivery, Driver, new { bags = 2 }));

        await using var db = fixture.NewDb();
        var order = await db.Orders.AsNoTracking().SingleAsync(o => o.Id == id);
        Assert.Equal(OrderStatus.OutForDelivery, order.Status);
        Assert.NotNull(order.OutAt);
        var history = await History(id);
        Assert.Equal(before + 1, history.Count);
        var line = Assert.Single(history, e => e.ToStatus == OrderStatus.OutForDelivery);
        Assert.Equal(OrderStatus.Ready, line.FromStatus);
        Assert.Equal(ApiFixture.SidiBrahim, line.ActorId);
        Assert.Equal(2, JsonDocument.Parse(line.Data).RootElement.GetProperty("bags").GetInt32());

        // Nobody answered: back to the laundry's shelf, and the hour it was ready does not change.
        Assert.True(await Move(id, OrderStatus.Ready, Driver));
        Assert.Equal(order.ReadyAt, (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == id)).ReadyAt);
        Assert.Equal(before + 2, (await History(id)).Count);
    }

    [Fact]
    public async Task A_refused_move_leaves_no_trace()
    {
        var id = await Seeded("TY-2481", OrderStatus.Washing);
        var before = (await History(id)).Count;

        Assert.False(await Move(id, OrderStatus.Delivered, Driver));
        Assert.False(await Move(id, OrderStatus.Ready, Driver)); // the laundry's move, not the driver's

        await Seeded("TY-2481", OrderStatus.Washing);
        Assert.Equal(before, (await History(id)).Count);
    }

    [Fact]
    public async Task An_order_on_hold_waits()
    {
        var id = await Seeded("TY-2477", OrderStatus.PickedUp);
        await using var db = fixture.NewDb();
        await db.Orders.Where(o => o.Id == id).ExecuteUpdateAsync(set => set.SetProperty(o => o.OnHold, true));
        Assert.False(await Move(id, OrderStatus.AtLaundry, Laundry));

        await db.Orders.Where(o => o.Id == id).ExecuteUpdateAsync(set => set.SetProperty(o => o.OnHold, false));
        Assert.True(await Move(id, OrderStatus.AtLaundry, Laundry));
    }

    [Fact]
    public async Task Ten_people_who_cancel_at_once_cancel_it_once()
    {
        var id = await Seeded("TY-2482", OrderStatus.Placed);
        var before = (await History(id)).Count;

        var results = await Task.WhenAll(Enumerable.Range(0, 10).Select(_ => Move(id, OrderStatus.Cancelled, Owner)));

        Assert.Single(results, moved => moved);
        Assert.Equal(before + 1, (await History(id)).Count);
    }

    [Fact]
    public async Task Locking_needs_a_transaction_and_an_unknown_order_is_null()
    {
        await using var db = fixture.NewDb();
        await Assert.ThrowsAsync<InvalidOperationException>(() => OrderMoves.LockAsync(db, Guid.NewGuid(), CancellationToken.None));

        await using var transaction = await db.Database.BeginTransactionAsync();
        Assert.Null(await OrderMoves.LockAsync(db, Guid.NewGuid(), CancellationToken.None));
    }

    private async Task<Guid> Seeded(string code, string status)
    {
        await using var db = fixture.NewDb();
        var order = await db.Orders.AsNoTracking().SingleAsync(o => o.Code == code);
        Assert.Equal(status, order.Status);
        return order.Id;
    }

    private async Task<bool> Move(Guid orderId, string to, Actor actor, object? data = null)
    {
        await using var db = fixture.NewDb();
        await using var transaction = await db.Database.BeginTransactionAsync();
        var order = await OrderMoves.LockAsync(db, orderId, CancellationToken.None);
        var moved = OrderMoves.TryMove(db, order!, to, actor, DateTimeOffset.UtcNow, data);
        await db.SaveChangesAsync();
        await transaction.CommitAsync();
        return moved;
    }

    private async Task<List<OrderEvent>> History(Guid orderId)
    {
        await using var db = fixture.NewDb();
        return await db.OrderEvents.AsNoTracking().Where(e => e.OrderId == orderId).OrderBy(e => e.CreatedAt).ToListAsync();
    }
}
