using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Slots;

namespace Thiyabi.IntegrationTests;

public sealed class SlotTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private const string Path = "/v1/customer/slots";
    private static int _minute;

    [Fact]
    public async Task Windows_open_seven_days_ahead_and_only_once()
    {
        var sunday = new DateOnly(2030, 1, 6);
        await using var db = fixture.NewDb();

        // The seed has four windows on each day of the week: today and seven days ahead make eight days.
        Assert.Equal(32, await SlotWindows.OpenAsync(db, sunday, CancellationToken.None));
        Assert.Equal(0, await SlotWindows.OpenAsync(db, sunday, CancellationToken.None));
        Assert.Equal(4, await SlotWindows.OpenAsync(db, sunday.AddDays(1), CancellationToken.None));

        var fourPm = Utc(6, 16);
        var window = await db.Slots.AsNoTracking().SingleAsync(s => s.StartsAt == fourPm);
        Assert.Equal(sunday, window.Day);
        Assert.Equal(Utc(6, 18), window.EndsAt);
        Assert.Equal(Utc(6, 15), window.BookableUntil);
        Assert.Equal(Utc(7, 19), window.ReturnDueAt);
        Assert.Equal(Utc(7, 14), window.LaundryDueAt);
        Assert.Equal(20, window.Capacity);

        static DateTime Utc(int day, int hour) => new(2030, 1, day, hour, 0, 0, DateTimeKind.Utc);
    }

    [Fact]
    public async Task Two_workers_at_once_open_each_window_once()
    {
        var day = new DateOnly(2031, 1, 5);

        var opened = await Task.WhenAll(Enumerable.Range(0, 2).Select(async _ =>
        {
            await using var db = fixture.NewDb();
            return await SlotWindows.OpenAsync(db, day, CancellationToken.None);
        }));

        Assert.Equal(32, opened.Sum());
    }

    [Fact]
    public async Task Forty_people_race_for_eight_places_and_eight_get_in()
    {
        var id = await NewSlot(capacity: 8);

        var results = await Task.WhenAll(Enumerable.Range(0, 40).Select(_ => Take(id)));

        Assert.Equal(8, results.Count(r => r == PlaceResult.Taken));
        Assert.Equal(32, results.Count(r => r == PlaceResult.Full));
        await using var db = fixture.NewDb();
        Assert.Equal(8, (await db.Slots.AsNoTracking().SingleAsync(s => s.Id == id)).Reserved);
    }

    [Fact]
    public async Task Closed_past_and_unknown_windows_take_nobody()
    {
        Assert.Equal(PlaceResult.Closed, await Take(await NewSlot(closed: true)));
        Assert.Equal(PlaceResult.Closed, await Take(await NewSlot(past: true)));
        Assert.Equal(PlaceResult.Closed, await Take(Guid.NewGuid()));
    }

    [Fact]
    public async Task The_customer_sees_every_window_with_its_state()
    {
        var open = await NewSlot();
        var full = await NewSlot(capacity: 1);
        await Take(full);
        var closed = await NewSlot(closed: true);
        var past = await NewSlot(past: true);

        var days = await List();

        Assert.Equal(4, days.Count);
        var states = days.SelectMany(d => d.GetProperty("slots").EnumerateArray())
            .ToDictionary(s => s.GetProperty("id").GetGuid(), s => s.GetProperty("state").GetString());
        Assert.Equal("open", states[open]);
        Assert.Equal("full", states[full]);
        Assert.Equal("closed", states[closed]);
        Assert.Equal("past", states[past]);
    }

    [Fact]
    public async Task The_setting_decides_how_many_days_show()
    {
        await using var db = fixture.NewDb();
        db.AppSettings.Add(new AppSetting { Key = "bookingDays", Value = "2", UpdatedAt = DateTime.UtcNow });
        await db.SaveChangesAsync();

        var days = await List();

        await db.AppSettings.Where(s => s.Key == "bookingDays").ExecuteDeleteAsync();
        Assert.Equal(2, days.Count);
    }

    [Fact]
    public async Task Windows_need_a_customers_token()
    {
        var client = fixture.Api.CreateClient();
        Assert.Equal(HttpStatusCode.Unauthorized, (await client.GetAsync(Path)).StatusCode);

        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", await Token(ApiFixture.SidiBrahim, Auth.Apps.Driver));
        Assert.Equal(HttpStatusCode.Forbidden, (await client.GetAsync(Path)).StatusCode);
    }

    [Theory]
    [InlineData("2026-12-31T00:00:00Z", 10)]
    [InlineData("2026-12-31T00:10:00Z", 24 * 60)]
    [InlineData("2026-12-31T23:40:00Z", 30)]
    public void The_job_runs_at_ten_past_midnight(string now, int minutes) =>
        Assert.Equal(TimeSpan.FromMinutes(minutes),
            OpenWindowsJob.UntilNextRun(DateTimeOffset.Parse(now, System.Globalization.CultureInfo.InvariantCulture)));

    private async Task<PlaceResult> Take(Guid slotId)
    {
        await using var db = fixture.NewDb();
        return await SlotWindows.TakePlaceAsync(db, slotId, DateTimeOffset.UtcNow, CancellationToken.None);
    }

    /// <summary>A window tomorrow, at a minute no other window uses.</summary>
    private async Task<Guid> NewSlot(int capacity = 20, bool closed = false, bool past = false)
    {
        var id = Guid.CreateVersion7();
        var day = DateOnly.FromDateTime(DateTime.UtcNow).AddDays(1);
        var startsAt = day.ToDateTime(new TimeOnly(5, Interlocked.Increment(ref _minute)), DateTimeKind.Utc);
        await using var db = fixture.NewDb();
        db.Slots.Add(new Thiyabi.Api.Infrastructure.Database.Entities.Slot
        {
            Id = id,
            Day = day,
            StartsAt = startsAt,
            EndsAt = startsAt.AddHours(2),
            BookableUntil = past ? DateTime.UtcNow.AddMinutes(-1) : startsAt,
            ReturnDueAt = startsAt.AddDays(1),
            LaundryDueAt = startsAt.AddDays(1),
            Capacity = capacity,
            IsClosed = closed,
        });
        await db.SaveChangesAsync();
        return id;
    }

    private async Task<List<JsonElement>> List()
    {
        var client = fixture.Api.CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", await Token(ApiFixture.Mariem, Auth.Apps.Customer));
        return (await client.GetFromJsonAsync<List<JsonElement>>(Path))!;
    }

    private async Task<string> Token(Guid userId, string app)
    {
        var (sessions, scope) = fixture.Resolve<Sessions>();
        using (scope)
        {
            var tokens = sessions.Start(userId, app, new DeviceInfo("Itel", "android", "1.0.0"), ip: null);
            await scope.ServiceProvider.GetRequiredService<ThiyabiDb>().SaveChangesAsync();
            return tokens.AccessToken;
        }
    }
}
