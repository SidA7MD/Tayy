using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Modules.Evening;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Api.Modules.Settings;

namespace Thiyabi.IntegrationTests;

/// <summary>One evening a day: book until 18:00, collect, one visit to each laundry, deliver what was taken the evening before.</summary>
public sealed class EveningTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Plan = "/v1/admin/evening-plan";
    private static readonly string[] Two = ["A", "B"];

    private static DateOnly Today => DateOnly.FromDateTime(DateTime.UtcNow);

    [Fact]
    public async Task Saving_the_plan_leaves_one_window_a_day_that_comes_back_the_day_after()
    {
        var owner = await fixture.AdminAsync("owner");

        var saved = await owner.PutAsJsonAsync(Plan, Body()).Json();

        Assert.True(saved.GetProperty("active").GetBoolean());
        Assert.Equal("23:59", (await owner.GetAsync(Plan).Json()).GetProperty("deliverUntil").GetString());
        await using var db = fixture.NewDb();
        Assert.Equal(7, await db.SlotTemplates.CountAsync(t => t.IsActive));
        var coming = await db.Slots.AsNoTracking().Where(s => s.Day > Today && !s.IsClosed).OrderBy(s => s.Day).ToListAsync();
        Assert.Equal(7, coming.Count);
        Assert.All(coming, s => Assert.Equal(
            (s.Day.ToDateTime(new(18, 0), DateTimeKind.Utc), s.Day.AddDays(1).ToDateTime(new(23, 59), DateTimeKind.Utc), s.Day.AddDays(1).ToDateTime(new(19, 30), DateTimeKind.Utc)),
            (s.BookableUntil, s.ReturnDueAt, s.LaundryDueAt)));

        // A day of rest: nothing is collected on it.
        var rest = (int)Today.AddDays(2).DayOfWeek;
        await owner.PutAsJsonAsync(Plan, Body(weekdays: [.. Enumerable.Range(0, 7).Where(d => d != rest)])).Json();
        Assert.False(await db.Slots.AnyAsync(s => s.Day == Today.AddDays(2) && !s.IsClosed));
        await owner.PutAsJsonAsync(Plan, Body()).Json();
        Assert.True(await db.Slots.AnyAsync(s => s.Day == Today.AddDays(2) && !s.IsClosed));
    }

    [Fact]
    public async Task Hours_that_do_not_follow_each_other_are_refused()
    {
        var owner = await fixture.AdminAsync("owner");

        var wrong = await owner.PutAsJsonAsync(Plan, Body(bookUntil: "19:00", readyBy: "21:00", weekdays: []))
            .Problem(HttpStatusCode.BadRequest, "validation_failed");

        Assert.Equal(["collectFrom", "readyBy", "weekdays"], wrong.Fields());
        await (await fixture.AdminAsync("dispatcher")).PutAsJsonAsync(Plan, Body()).Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task Booking_opens_in_the_morning_and_closes_in_the_evening()
    {
        await (await fixture.AdminAsync("owner")).PutAsJsonAsync(Plan, Body()).Json();
        var day = Today.AddDays(1);

        Assert.Equal(new BookingState("closed", null, At(day, 8)), await StateAsync(At(day, 7)));
        Assert.Equal(new BookingState("open", At(day, 18), null), await StateAsync(At(day, 10)));
        Assert.Equal(new BookingState("closed", null, At(day.AddDays(1), 8)), await StateAsync(At(day, 18, 30)));

        await using var db = fixture.NewDb();
        await db.Slots.Where(s => s.Day == day).ExecuteUpdateAsync(set => set.SetProperty(s => s.Reserved, s => s.Capacity));
        Assert.Equal(new BookingState("full", null, At(day.AddDays(1), 8)), await StateAsync(At(day, 10)));
        await db.Slots.Where(s => s.Day == day).ExecuteUpdateAsync(set => set.SetProperty(s => s.Reserved, 0));
    }

    [Fact]
    public async Task When_booking_closes_every_order_goes_to_the_laundry_in_one_trip()
    {
        var driverId = await fixture.NewDriverAsync();
        await (await fixture.AdminAsync("owner")).PutAsJsonAsync(Plan, Body(laundryId: TestOrders.EnNour, driverId: driverId)).Json();
        List<Guid> orders = [await fixture.NewOrderAsync(), await fixture.NewOrderAsync()];
        await using var db = fixture.NewDb();
        await db.Orders.Where(o => orders.Contains(o.Id)).ExecuteUpdateAsync(set => set
            .SetProperty(o => o.PickupFrom, At(Today, 18)).SetProperty(o => o.PickupTo, At(Today, 20)));

        // He sees that there is work, before it is his.
        var before = await Rounds.ReadAsync(db, driverId, Today, "fr", At(Today, 17), CancellationToken.None);
        Assert.True(before.WaitingOrders >= 2);
        Assert.Equal(At(Today, 18), before.SentAt);
        Assert.Null(await EveningJob.RunAsync(db, At(Today, 17, 59), CancellationToken.None));
        var sent = await EveningJob.RunAsync(db, At(Today, 18, 1), CancellationToken.None);

        Assert.True(sent!.Sent >= 2);
        Assert.All(await db.Orders.AsNoTracking().Where(o => orders.Contains(o.Id)).ToListAsync(), o => Assert.Equal("dispatched", o.Status));
        var types = (await (await fixture.DriverAsync(driverId)).GetAsync("/v1/driver/round").Json()).GetProperty("stops").EnumerateArray()
            .Select(s => s.GetProperty("type").GetString()!).ToList();
        Assert.Equal(types.Order(StringComparer.Ordinal).Reverse(), types); // every pickup, then the laundry
        Assert.Null((await Rounds.ReadAsync(db, driverId, Today, "fr", At(Today, 18, 2), CancellationToken.None)).SentAt);
        Assert.Equal(0, (await EveningJob.RunAsync(db, At(Today, 18, 2), CancellationToken.None))!.Sent);
    }

    [Fact]
    public async Task One_visit_and_one_code_for_everything_a_laundry_has()
    {
        var admin = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var first = await fixture.DispatchedAsync(admin, driverId);
        var second = await fixture.DispatchedAsync(admin, driverId);
        await admin.PutAtAsync(first, "ready");
        await admin.PutAtAsync(second, "ready");
        await using var db = fixture.NewDb();
        await db.Stops.Where(s => s.DriverId == driverId).ExecuteUpdateAsync(set => set.SetProperty(s => s.Day, Today));
        await db.Orders.Where(o => o.Id == first).ExecuteUpdateAsync(set => set.SetProperty(o => o.LaundryCode, "1111"));
        var driver = await fixture.DriverAsync(driverId);

        await Act(driver, first, "laundry_collect", "start", new { occurredAt = Now() }).Json();
        await Act(driver, first, "laundry_collect", "arrive", new { occurredAt = Now() }).Json();

        Assert.Equal("arrived", (await db.Stops.AsNoTracking().SingleAsync(s => s.OrderId == second && s.Type == "laundry_collect")).Status);
        await Act(driver, first, "laundry_collect", "collect", new { bagLetters = Two, code = "1111", occurredAt = Now() }).Json();
        await Act(driver, second, "laundry_collect", "collect", new { bagLetters = Two, code = "9998", occurredAt = Now() })
            .Problem(HttpStatusCode.UnprocessableEntity, "code_wrong");
        await Act(driver, second, "laundry_collect", "collect", new { bagLetters = Two, code = "1111", occurredAt = Now() }).Json();
    }

    [Fact]
    public async Task Tonight_shows_what_is_left_and_can_be_closed_by_hand()
    {
        await (await fixture.AdminAsync("owner")).PutAsJsonAsync(Plan, Body()).Json();
        var admin = await fixture.AdminAsync("dispatcher");

        var evening = await admin.GetAsync("/v1/admin/evening").Json();
        Assert.True(evening.GetProperty("planned").GetBoolean());
        Assert.Equal("closed", (await admin.PutAsJsonAsync("/v1/admin/evening/booking", new { open = false }).Json()).GetProperty("booking").GetProperty("state").GetString());
        await admin.PutAsJsonAsync("/v1/admin/evening/booking", new { open = true }).Json();
        await admin.PutAsJsonAsync("/v1/admin/evening/booking", new { }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await (await fixture.AdminAsync("finance")).GetAsync("/v1/admin/evening").Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public void Each_visit_takes_its_minutes_and_a_late_driver_moves_the_hours()
    {
        var plan = EveningPlan.Proposed with { Active = true };
        List<Guid> ids = [.. Enumerable.Range(0, 5).Select(_ => Guid.NewGuid())];
        List<(Guid, string, string)> stops =
            [(ids[0], "pickup", "done"), (ids[1], "pickup", "pending"), (ids[2], "laundry_dropoff", "pending"), (ids[3], "delivery", "pending"), (ids[4], "delivery", "pending")];

        var onTime = Arrivals.Expected(plan, Today, stops, At(Today, 18, 5));
        var late = Arrivals.Expected(plan, Today, stops, At(Today, 21));

        Assert.False(onTime.ContainsKey(ids[0]));
        Assert.Equal([At(Today, 18, 12), At(Today, 20), At(Today, 20), At(Today, 20, 12)], ids.Skip(1).Select(id => onTime[id]));
        Assert.Equal([At(Today, 21), At(Today, 21, 12), At(Today, 21, 12), At(Today, 21, 24)], ids.Skip(1).Select(id => late[id]));
        Assert.Equal(new Arrival(At(Today, 20, 30), At(Today, 21, 30)), Arrivals.Around(At(Today, 20, 48)));
    }

    private static object Body(
        string bookUntil = "18:00", string readyBy = "19:30", List<int>? weekdays = null, Guid? laundryId = null, Guid? driverId = null) => new
        {
            bookFrom = "08:00",
            bookUntil,
            collectFrom = "18:00",
            collectUntil = "20:00",
            readyBy,
            warnAt = "16:00",
            deliverFrom = "20:00",
            deliverUntil = "23:59",
            places = 8,
            minutesPerVisit = 12,
            weekdays = weekdays ?? [0, 1, 2, 3, 4, 5, 6],
            laundryId,
            driverId,
            autoSend = true,
        };

    private async Task<BookingState> StateAsync(DateTime at)
    {
        await using var db = fixture.NewDb();
        return (await Bookings.ReadAsync(db, await SettingValues.LoadAsync(db, CancellationToken.None), at, CancellationToken.None)).Booking;
    }

    private async Task<HttpResponseMessage> Act(HttpClient driver, Guid order, string type, string action, object body) =>
        await driver.Once($"/v1/driver/stops/{await fixture.StopAsync(order, type)}/{action}", body);

    private static DateTime At(DateOnly day, int hour, int minute = 0) => day.ToDateTime(new(hour, minute), DateTimeKind.Utc);

    private static DateTimeOffset Now() => DateTimeOffset.UtcNow;
}
