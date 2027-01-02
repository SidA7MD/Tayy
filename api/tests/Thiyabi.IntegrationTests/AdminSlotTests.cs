using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Slots;

namespace Thiyabi.IntegrationTests;

public sealed class AdminSlotTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Templates = "/v1/admin/slot-templates";
    private static readonly DateOnly Today = DateOnly.FromDateTime(DateTime.UtcNow);

    [Fact]
    public async Task The_week_is_listed_with_its_hours()
    {
        var owner = await fixture.AdminAsync("owner");

        var week = await owner.GetAsync(Templates).Json();

        var sundayNoon = Assert.Single(week.EnumerateArray(),
            w => w.GetProperty("weekday").GetInt32() == 0 && w.GetProperty("from").GetString() == "12:00");
        Assert.Equal("14:00", sundayNoon.GetProperty("to").GetString());
        Assert.Equal("19:00", sundayNoon.GetProperty("returnBy").GetString());
        Assert.Equal(20, sundayNoon.GetProperty("capacity").GetInt32());
    }

    [Fact]
    public async Task Whoever_takes_orders_by_phone_sees_every_window_that_is_open()
    {
        var days = (await (await fixture.AdminAsync("support")).GetAsync("/v1/admin/slots").Json()).EnumerateArray().ToList();

        Assert.Equal(8, days.Count); // the customer sees 4
        Assert.Equal(Today.ToString("yyyy-MM-dd"), days[0].GetProperty("day").GetString());
        Assert.NotEmpty(days[1].GetProperty("slots").EnumerateArray()); // open or closed: other tests here close windows
        await (await fixture.AdminAsync("finance")).GetAsync("/v1/admin/slots").Problem(HttpStatusCode.Forbidden, "forbidden");
    }

    [Fact]
    public async Task A_new_hour_moves_the_windows_nobody_booked_and_leaves_the_booked_ones()
    {
        var owner = await fixture.AdminAsync("owner");
        var (template, free, booked) = await NewWeekly(new TimeOnly(6, 0));

        var saved = await owner.PutAsJsonAsync($"{Templates}/{template}", Window(Day(5), "06:30", "08:30", capacity: 9)).Json();

        Assert.Equal("06:30", saved.GetProperty("from").GetString());
        await using var db = fixture.NewDb();
        var moved = await db.Slots.AsNoTracking().SingleAsync(s => s.Id == free);
        Assert.Equal(new TimeSpan(6, 30, 0), moved.StartsAt.TimeOfDay);
        Assert.Equal(new TimeSpan(5, 30, 0), moved.BookableUntil.TimeOfDay);
        Assert.Equal(9, moved.Capacity);
        var kept = await db.Slots.AsNoTracking().SingleAsync(s => s.Id == booked);
        Assert.Equal(new TimeSpan(6, 0, 0), kept.StartsAt.TimeOfDay);
        Assert.Equal(9, kept.Capacity);
        Assert.True(kept.IsClosed); // new bookings go to the new hour
        var line = await db.AuditLogs.AsNoTracking().SingleAsync(a => a.EntityId == template);
        Assert.Equal("slot_template.saved", line.Action);
        Assert.NotNull(line.ActorId);
    }

    [Fact]
    public async Task Fewer_places_than_booked_are_refused_and_nothing_changes()
    {
        var owner = await fixture.AdminAsync("owner");
        var (template, _, booked) = await NewWeekly(new TimeOnly(7, 0));

        await owner.PutAsJsonAsync($"{Templates}/{template}", Window(Day(5), "07:00", "09:00", capacity: 1))
            .Problem(HttpStatusCode.Conflict, "capacity_below_reserved");

        await using var db = fixture.NewDb();
        Assert.Equal(20, (await db.Slots.AsNoTracking().SingleAsync(s => s.Id == booked)).Capacity);
        Assert.Equal(20, (await db.SlotTemplates.AsNoTracking().SingleAsync(t => t.Id == template)).Capacity);
    }

    [Fact]
    public async Task A_stopped_window_disappears_unless_somebody_booked_it()
    {
        var owner = await fixture.AdminAsync("owner");
        var (template, free, booked) = await NewWeekly(new TimeOnly(8, 0));

        await owner.PutAsJsonAsync($"{Templates}/{template}", Window(Day(5), "08:00", "10:00", active: false)).Json();

        await using var db = fixture.NewDb();
        Assert.False(await db.Slots.AnyAsync(s => s.Id == free));
        Assert.True((await db.Slots.AsNoTracking().SingleAsync(s => s.Id == booked)).IsClosed);
    }

    [Fact]
    public async Task Wrong_hours_a_taken_hour_and_an_unknown_window_are_refused()
    {
        var owner = await fixture.AdminAsync("owner");
        var (template, _, _) = await NewWeekly(new TimeOnly(9, 0));

        var problem = await owner.PutAsJsonAsync($"{Templates}/{template}", new { weekday = 7, from = "9h", to = "08:00", capacity = -1 })
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(
            ["capacity", "cutoffMinutes", "from", "isActive", "laundryReadyBy", "returnBy", "returnDays", "weekday"], problem.Fields());
        await owner.PutAsJsonAsync($"{Templates}/{template}", Window(Day(5), "12:00", "14:00"))
            .Problem(HttpStatusCode.BadRequest, "validation_failed");
        // Washed before it is collected: every order of this window would be late from its first minute.
        var tooEarly = await owner.PutAsJsonAsync($"{Templates}/{template}", new
        {
            weekday = Day(5),
            from = "15:00",
            to = "16:00",
            capacity = 5,
            cutoffMinutes = 0,
            returnDays = 0,
            returnBy = "19:00",
            laundryReadyBy = "14:00",
            isActive = true,
        }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["laundryReadyBy"], tooEarly.Fields());
        await owner.PutAsJsonAsync($"{Templates}/{Guid.NewGuid()}", Window(1, "10:00", "11:00"))
            .Problem(HttpStatusCode.NotFound, "not_found");
    }

    [Fact]
    public async Task Closing_a_day_answers_with_the_bookings_to_call()
    {
        var owner = await fixture.AdminAsync("owner");
        var placed = await SeededWindow("TY-2482");
        var holiday = Today.AddDays(20).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc);

        var touched = await owner.PostAsJsonAsync("/v1/admin/slot-closures", new { from = placed, to = placed.AddDays(2), reason = "Tempête de sable" })
            .Json(HttpStatusCode.Created);
        var none = await owner.PostAsJsonAsync("/v1/admin/slot-closures", new { from = holiday, to = holiday.AddDays(1), reason = "Aïd" })
            .Json(HttpStatusCode.Created);

        Assert.Equal(["TY-2482"], touched.EnumerateArray().Select(o => o.GetProperty("code").GetString()));
        Assert.Equal(412, touched[0].GetProperty("total").GetInt32());
        Assert.False(touched[0].GetProperty("totalIsFinal").GetBoolean());
        Assert.Equal(0, none.GetArrayLength());

        // The holiday is further than the nightly job looks: its windows exist now, closed, and stay closed.
        await using var db = fixture.NewDb();
        var closed = await db.Slots.AsNoTracking().Where(s => s.Day == Today.AddDays(20)).ToListAsync();
        Assert.NotEmpty(closed);
        Assert.All(closed, s => Assert.True(s.IsClosed));
        await SlotWindows.OpenAsync(db, Today.AddDays(15), CancellationToken.None);
        Assert.False(await db.Slots.AnyAsync(s => s.Day == Today.AddDays(20) && !s.IsClosed));
    }

    [Theory]
    [InlineData("dispatcher")]
    [InlineData("support")]
    [InlineData("finance")]
    public async Task Only_the_owner_changes_windows(string role)
    {
        var client = await fixture.AdminAsync(role);

        await client.GetAsync(Templates).Problem(HttpStatusCode.Forbidden, "forbidden");
        await client.PostAsJsonAsync("/v1/admin/slot-closures", new { }).Problem(HttpStatusCode.Forbidden, "forbidden");
        await fixture.Api.CreateClient().GetAsync(Templates).Problem(HttpStatusCode.Unauthorized, "unauthenticated");
    }

    private static int Day(int ahead) => (int)Today.AddDays(ahead).DayOfWeek;

    private static object Window(int weekday, string from, string to, int capacity = 20, bool active = true) => new
    {
        weekday,
        from,
        to,
        capacity,
        cutoffMinutes = 60,
        returnDays = 1,
        returnBy = "19:00",
        laundryReadyBy = "14:00",
        isActive = active,
    };

    /// <summary>A weekly window of its own, with one coming window free and one, a week later, with two places booked.</summary>
    private async Task<(Guid Template, Guid Free, Guid Booked)> NewWeekly(TimeOnly startsAt)
    {
        var template = new SlotTemplate
        {
            Id = Guid.CreateVersion7(),
            Weekday = Day(5),
            StartsAt = startsAt,
            EndsAt = startsAt.AddHours(2),
            Capacity = 20,
            CutoffMinutes = 60,
            ReturnDays = 1,
            ReturnBy = new TimeOnly(19, 0),
            LaundryReadyBy = new TimeOnly(14, 0),
            IsActive = true,
        };
        await using var db = fixture.NewDb();
        db.SlotTemplates.Add(template);
        await db.SaveChangesAsync();
        await SlotWindows.OpenAsync(db, Today, Today.AddDays(12), CancellationToken.None);
        var windows = (await db.Slots.Where(s => s.Day == Today.AddDays(5) || s.Day == Today.AddDays(12)).ToListAsync())
            .Where(s => TimeOnly.FromDateTime(s.StartsAt) == startsAt).OrderBy(s => s.Day).ToList();
        windows[1].Reserved = 2;
        await db.SaveChangesAsync();
        return (template.Id, windows[0].Id, windows[1].Id);
    }

    private async Task<DateTime> SeededWindow(string code)
    {
        await using var db = fixture.NewDb();
        return (await db.Orders.AsNoTracking().SingleAsync(o => o.Code == code)).PickupFrom;
    }
}
