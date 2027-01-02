using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Bankily;
using Thiyabi.Api.Modules.Finance;

namespace Thiyabi.IntegrationTests;

/// <summary>Phase 5: every ouguiya is explained. Each test ends with the nightly check of the money, which must find nothing.</summary>
public sealed class FinanceTests(ApiFixture fixture) : IClassFixture<ApiFixture>
{
    private static readonly string[] Two = ["A", "B"];

    [Fact]
    public async Task Cash_goes_from_the_door_to_the_office_and_a_gap_is_a_loss()
    {
        var admin = await fixture.AdminAsync("finance");
        var owner = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        await driver.Once("/v1/driver/cash/handovers", new { declared = 0 }).Problem(HttpStatusCode.Conflict, "nothing_to_hand_over");
        await Deliver(owner, driver, driverId, "cash");

        var cash = await driver.GetAsync("/v1/driver/cash").Json();
        Assert.Equal(638, Number(cash, "balance"));
        Assert.Equal(638, Number(cash.GetProperty("lines").EnumerateArray().Single(), "amount"));
        Assert.Equal(JsonValueKind.Null, cash.GetProperty("openHandover").ValueKind);

        var before = await admin.GetAsync("/v1/admin/finance/summary").Json();
        var declared = await driver.Once("/v1/driver/cash/handovers", new { declared = 630 }).Json(HttpStatusCode.Created);
        Assert.Equal((638, 630), (Number(declared, "expected"), Number(declared, "declared")));
        await driver.Once("/v1/driver/cash/handovers", new { declared = 630 }).Problem(HttpStatusCode.Conflict, "handover_open");

        // What he takes after it belongs to the next one.
        await Deliver(owner, driver, driverId, "cash");
        var next = await driver.GetAsync("/v1/driver/cash").Json();
        Assert.Equal(638, Number(next, "balance"));
        Assert.Single(next.GetProperty("lines").EnumerateArray());
        Assert.Equal(638, Number(next.GetProperty("openHandover"), "expected"));
        Assert.Equal(638, Number(await driver.GetAsync("/v1/driver/round").Json(), "cashOnHand"));

        var id = declared.GetProperty("id").GetGuid();
        Assert.Equal(id, (await admin.GetAsync("/v1/admin/handovers?status=declared").Json())[0].GetProperty("id").GetGuid());
        await owner.Once($"/v1/admin/handovers/{id}/confirm", new { }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        var counted = await admin.Once($"/v1/admin/handovers/{id}/confirm", new { counted = 628 }).Json();
        Assert.Equal("confirmed", counted.GetProperty("status").GetString());
        Assert.Equal((638, 628, -10), (Number(counted, "expected"), Number(counted, "counted"), Number(counted, "difference")));
        await admin.Once($"/v1/admin/handovers/{id}/confirm", new { counted = 638 }).Problem(HttpStatusCode.Conflict, "invalid_transition");

        Assert.Equal(638, Number(await driver.GetAsync("/v1/driver/cash").Json(), "balance"));
        var mine = (await driver.GetAsync("/v1/driver/cash/handovers").Json()).EnumerateArray().Single();
        Assert.Equal(-10, Number(mine, "difference"));
        var after = await admin.GetAsync("/v1/admin/finance/summary").Json();
        Assert.Equal(628, Number(after, "cashAtOffice") - Number(before, "cashAtOffice"));
        Assert.Equal(10, Number(after, "cashShortage") - Number(before, "cashShortage"));
        Assert.Equal(0, Number(after, "cashWithDrivers") - Number(before, "cashWithDrivers")); // one order in, one handover out

        // The office puts its cash on Bankily, from which the laundries are paid. Never more than it has.
        var office = Number(after, "cashAtOffice");
        var tooMuch = await admin.Once("/v1/admin/finance/deposits", new { amount = office + 1, reference = "BK-1" }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        Assert.Equal(["amount"], tooMuch.Fields());
        var deposit = await admin.Once("/v1/admin/finance/deposits", new { amount = 600, reference = "BK-77120" }).Json(HttpStatusCode.Created);
        Assert.Equal(office - 600, Number(deposit, "cashAtOffice"));
        var moved = await admin.GetAsync("/v1/admin/finance/summary").Json();
        Assert.Equal(600, Number(moved, "bankilyBalance") - Number(after, "bankilyBalance"));
        Assert.Equal(Number(after, "margin"), Number(moved, "margin"));

        var history = await driver.GetAsync("/v1/driver/history").Json();
        Assert.Equal(1276, Number(history, "cash"));
        Assert.Equal(4, Number(history, "missions")); // two pickups and two deliveries
        await driver.GetAsync("/v1/driver/history?month=2026-13").Problem(HttpStatusCode.BadRequest, "validation_failed");
        await MoneyAddsUp();
    }

    [Fact]
    public async Task A_laundry_is_paid_once_for_what_left_it()
    {
        var owner = await fixture.AdminAsync("owner");
        var laundry = await fixture.LaundryAsync(TestOrders.AtEnNour);
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        var waiting = Number(await laundry.GetAsync("/v1/laundry/earnings").Json(), "total");
        var gone = await Deliver(owner, driver, driverId, "cash");
        var still = await fixture.DispatchedAsync(owner, driverId);
        await owner.PutAtAsync(still, "ready");

        var earnings = await laundry.GetAsync("/v1/laundry/earnings").Json();
        Assert.Equal(waiting + 1200, Number(earnings, "total"));
        Assert.Equal(Number(earnings, "total"), earnings.GetProperty("days").EnumerateArray().Sum(d => Number(d, "amount")));
        Assert.Equal(DayOfWeek.Thursday, DateOnly.Parse(earnings.GetProperty("nextPayoutOn").GetString()!, System.Globalization.CultureInfo.InvariantCulture).DayOfWeek);

        await owner.Once("/v1/admin/payouts", new { cutoffAt = DateTimeOffset.UtcNow.AddHours(1) }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        await owner.Once("/v1/admin/payouts", new { cutoffAt = DateTimeOffset.UtcNow.AddYears(-1) }).Problem(HttpStatusCode.Conflict, "nothing_to_pay");
        var cutoffAt = DateTimeOffset.UtcNow;
        var payout = await Prepare(owner, cutoffAt);
        Assert.Equal("prepared", payout.GetProperty("status").GetString());
        Assert.Equal(payout.ToString(), (await Prepare(owner, cutoffAt)).ToString()); // twice changes nothing
        var id = payout.GetProperty("id").GetGuid();

        // The order that is still at the laundry waits for the next payout.
        var left = Number(await laundry.GetAsync("/v1/laundry/earnings").Json(), "total");
        Assert.Equal(Number(earnings, "total") - Number(payout, "amount"), left);
        Assert.True(left >= 600);
        var inside = (await laundry.GetAsync($"/v1/laundry/payouts/{id}/orders").Json()).EnumerateArray().ToList();
        Assert.Contains(inside, o => o.GetProperty("orderId").GetGuid() == gone);
        Assert.DoesNotContain(inside, o => o.GetProperty("orderId").GetGuid() == still);
        Assert.Equal(Number(payout, "amount"), inside.Sum(o => Number(o, "amount")));
        await (await fixture.LaundryAsync(TestOrders.AtAlBaraka)).GetAsync($"/v1/laundry/payouts/{id}/orders").Problem(HttpStatusCode.NotFound, "not_found");

        await owner.Once($"/v1/admin/payouts/{id}/paid", new { reference = " " }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        var paid = await owner.Once($"/v1/admin/payouts/{id}/paid", new { reference = "BK-1" }).Json();
        Assert.Equal("paid", paid.GetProperty("status").GetString());
        await owner.Once($"/v1/admin/payouts/{id}/paid", new { reference = "BK-2" }).Problem(HttpStatusCode.Conflict, "invalid_transition");
        Assert.Equal("BK-1", (await laundry.GetAsync("/v1/laundry/earnings").Json()).GetProperty("lastPayout").GetProperty("reference").GetString());
        Assert.Equal(id, (await laundry.GetAsync("/v1/laundry/payouts?limit=1").Json()).GetProperty("items")[0].GetProperty("id").GetGuid());

        var history = await laundry.GetAsync("/v1/laundry/history?limit=1").Json();
        Assert.Single(history.GetProperty("items").EnumerateArray());
        Assert.NotNull(history.GetProperty("nextCursor").GetString());
        Assert.True(Number(history, "orders") >= 2);
        string code;
        await using (var db = fixture.NewDb())
        {
            code = (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == gone)).Code!;
        }

        var found = (await laundry.GetAsync($"/v1/laundry/history?q={code}").Json()).GetProperty("items").EnumerateArray().Single();
        Assert.Equal("paid", found.GetProperty("payment").GetString());
        Assert.Equal((19, 600), (Number(found, "pieces"), Number(found, "amount")));
        await laundry.GetAsync("/v1/laundry/history?q=abc&limit=0&cursor=x").Problem(HttpStatusCode.BadRequest, "validation_failed");
        await MoneyAddsUp();
    }

    [Fact]
    public async Task Bankily_says_yes_no_or_nothing_and_nobody_pays_twice()
    {
        var owner = await fixture.AdminAsync("owner");
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        var order = await fixture.DispatchedAsync(owner, driverId);
        HttpClient customer;
        await using (var db = fixture.NewDb())
        {
            customer = await fixture.CustomerAsync((await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order)).CustomerId);
        }

        await SetBankily(false);
        await Pay(customer, order, "4821").Problem(HttpStatusCode.ServiceUnavailable, "bankily_unavailable");
        await SetBankily(true);
        await Pay(customer, order, "4821").Problem(HttpStatusCode.Conflict, "not_final_price");
        await owner.PutAtAsync(order, "washing");
        await Pay(customer, order, "4821").Problem(HttpStatusCode.Conflict, "not_final_price"); // the laundry may still correct it
        await owner.PutAtAsync(order, "ready");
        Assert.Contains("pay_bankily", await Actions(customer, $"/v1/customer/orders/{order}"));
        Assert.Equal(["passcode", "payerPhone"], (await Pay(customer, order, "x", "123").Problem(HttpStatusCode.BadRequest, "validation_failed")).Fields());

        var refused = await Pay(customer, order, "0000").Json(HttpStatusCode.Created);
        Assert.Equal(("failed", "refused"), (refused.GetProperty("status").GetString(), refused.GetProperty("failureCode").GetString()));
        await Pay(customer, order, "5555").Problem(HttpStatusCode.ServiceUnavailable, "bankily_unavailable"); // nothing was asked: try again

        var unclear = await Pay(customer, order, "9999").Json(HttpStatusCode.Created);
        var id = unclear.GetProperty("id").GetGuid();
        Assert.Equal("pending", unclear.GetProperty("status").GetString());
        await Pay(customer, order, "4821").Problem(HttpStatusCode.Conflict, "payment_pending");
        Assert.DoesNotContain("pay_bankily", await Actions(customer, $"/v1/customer/orders/{order}"));
        await owner.Once($"/v1/admin/payments/{id}/check", new { found = false }).Problem(HttpStatusCode.Conflict, "invalid_transition"); // still being asked
        Assert.DoesNotContain(id, await Ids(owner, "/v1/admin/payments?status=pending"));

        var (bankily, scope) = fixture.Resolve<IBankily>();
        using (scope)
        {
            await using var db = fixture.NewDb();
            Assert.Equal(0, await BankilyCheckJob.CheckAsync(db, bankily, DateTimeOffset.UtcNow, CancellationToken.None)); // too soon
            Assert.Equal(1, await BankilyCheckJob.CheckAsync(db, bankily, DateTimeOffset.UtcNow.AddMinutes(2), CancellationToken.None));
        }

        var settled = await customer.GetAsync($"/v1/customer/payments/{id}").Json();
        Assert.Equal("confirmed", settled.GetProperty("status").GetString());
        Assert.Equal(638, Number(settled, "amount"));
        await Pay(customer, order, "4821").Problem(HttpStatusCode.Conflict, "already_paid");
        await (await fixture.CustomerAsync(ApiFixture.Cheikh)).GetAsync($"/v1/customer/payments/{Guid.NewGuid()}").Problem(HttpStatusCode.NotFound, "not_found");

        // The driver has nothing to ask at the door.
        await Collect(driver, order);
        await Stop(driver, order, "delivery", "deliver", new { method = "already_paid", amount = 0, occurredAt = DateTimeOffset.UtcNow }).Json();
        await using (var db = fixture.NewDb())
        {
            Assert.Equal(1, await db.LedgerEntries.CountAsync(e => e.OrderId == order && e.Type == "payment"));
            Assert.Equal("paid", (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order)).PaymentStatus);
        }

        await MoneyAddsUp();
    }

    [Fact]
    public async Task Two_taps_at_once_are_one_payment()
    {
        var owner = await fixture.AdminAsync("owner");
        var order = await fixture.DispatchedAsync(owner, await fixture.NewDriverAsync());
        await owner.PutAtAsync(order, "ready");
        await SetBankily(true);
        Guid customerId;
        await using (var db = fixture.NewDb())
        {
            customerId = (await db.Orders.AsNoTracking().SingleAsync(o => o.Id == order)).CustomerId;
        }

        var customer = await fixture.CustomerAsync(customerId);
        var answers = await Task.WhenAll(Enumerable.Range(0, 6).Select(_ => Pay(customer, order, "4821")));

        Assert.Single(answers, a => a.StatusCode == HttpStatusCode.Created);
        Assert.All(answers.Where(a => a.StatusCode != HttpStatusCode.Created), a => Assert.Equal(HttpStatusCode.Conflict, a.StatusCode));
        await MoneyAddsUp();
    }

    [Fact]
    public async Task A_transfer_at_the_door_is_money_once_it_is_found_and_goes_back_at_most_once()
    {
        var owner = await fixture.AdminAsync("owner");
        var finance = await fixture.AdminAsync("finance");
        var driverId = await fixture.NewDriverAsync();
        var driver = await fixture.DriverAsync(driverId);
        var found = await PaymentOf(await Deliver(owner, driver, driverId, "bankily"));
        var lost = await PaymentOf(await Deliver(owner, driver, driverId, "bankily"));
        Assert.Equal(0, Number(await driver.GetAsync("/v1/driver/cash").Json(), "balance"));
        Assert.Contains(found.Id, await Ids(finance, "/v1/admin/payments?status=pending"));

        var bankily = Number(await finance.GetAsync("/v1/admin/finance/summary").Json(), "bankilyBalance");
        Assert.Equal("confirmed", (await finance.Once($"/v1/admin/payments/{found.Id}/check", new { found = true }).Json()).GetProperty("status").GetString());
        Assert.Equal(bankily + 638, Number(await finance.GetAsync("/v1/admin/finance/summary").Json(), "bankilyBalance"));
        await finance.Once($"/v1/admin/payments/{found.Id}/check", new { found = true }).Problem(HttpStatusCode.Conflict, "invalid_transition");

        // Not on the statement: the order is unpaid, and its price can still change.
        Assert.Equal("failed", (await finance.Once($"/v1/admin/payments/{lost.Id}/check", new { found = false, note = "Absent" }).Json()).GetProperty("status").GetString());
        Assert.Contains("adjust_price", await Actions(finance, $"/v1/admin/orders/{lost.OrderId}"));
        await finance.Once($"/v1/admin/orders/{lost.OrderId}/adjustments", new { amount = -639, reason = "Tache" }).Problem(HttpStatusCode.BadRequest, "validation_failed");
        var cheaper = await finance.Once($"/v1/admin/orders/{lost.OrderId}/adjustments", new { amount = -38, reason = "Tache" }).Json();
        Assert.Equal(600, Number(cheaper.GetProperty("price"), "total"));
        await finance.Once($"/v1/admin/orders/{found.OrderId}/adjustments", new { amount = -38, reason = "Tache" }).Problem(HttpStatusCode.Conflict, "already_paid");

        object Refund(int amount) => new { amount, reference = "BK-R", reason = "Pièce perdue" };
        await finance.Once($"/v1/admin/payments/{found.Id}/refund", Refund(639)).Problem(HttpStatusCode.UnprocessableEntity, "refund_too_high");
        Assert.Equal("confirmed", (await finance.Once($"/v1/admin/payments/{found.Id}/refund", Refund(52)).Json()).GetProperty("status").GetString());
        await finance.Once($"/v1/admin/payments/{found.Id}/refund", Refund(587)).Problem(HttpStatusCode.UnprocessableEntity, "refund_too_high");
        Assert.Equal("refunded", (await finance.Once($"/v1/admin/payments/{found.Id}/refund", Refund(586)).Json()).GetProperty("status").GetString());
        await finance.Once($"/v1/admin/payments/{lost.Id}/refund", Refund(1)).Problem(HttpStatusCode.UnprocessableEntity, "refund_too_high");

        var csv = await finance.GetStringAsync("/v1/admin/finance/export");
        Assert.Contains("refund", csv, StringComparison.Ordinal);
        foreach (var line in csv.Split("\r\n", StringSplitOptions.RemoveEmptyEntries).Skip(1))
        {
            Assert.Equal(0, line.Split(';')[^9..].Sum(int.Parse));
        }

        await finance.GetAsync("/v1/admin/finance/summary?from=2027-02-01&to=2027-01-01").Problem(HttpStatusCode.BadRequest, "validation_failed");
        await (await fixture.AdminAsync("dispatcher")).GetAsync("/v1/admin/finance/summary").Problem(HttpStatusCode.Forbidden, "forbidden");
        await MoneyAddsUp();
    }

    private async Task MoneyAddsUp()
    {
        await using var db = fixture.NewDb();
        Assert.Empty(await MoneyCheck.RunAsync(db, CancellationToken.None));
    }

    private async Task SetBankily(bool on)
    {
        var value = on ? "true" : "false";
        await using var db = fixture.NewDb();
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            insert into app_settings (key, value) values ('bankilyEnabled', {value}::jsonb)
            on conflict (key) do update set value = excluded.value
            """);
    }

    /// <summary>An order from its pickup to its customer, 638 for him and 600 for En-Nour.</summary>
    private async Task<Guid> Deliver(HttpClient admin, HttpClient driver, Guid driverId, string method)
    {
        var order = await fixture.DispatchedAsync(admin, driverId);
        await Stop(driver, order, "pickup", "start").Json();
        await Stop(driver, order, "pickup", "pickup", new { bagLetters = Two, code = TestOrders.PickupCode, occurredAt = DateTimeOffset.UtcNow }).Json();
        await admin.PutAtAsync(order, "ready");
        await Collect(driver, order);
        var reference = method == "bankily" ? Guid.NewGuid().ToString("N") : null;
        await Stop(driver, order, "delivery", "deliver", new { method, amount = 638, reference, occurredAt = DateTimeOffset.UtcNow }).Json();
        return order;
    }

    private async Task Collect(HttpClient driver, Guid order)
    {
        await Stop(driver, order, "laundry_collect", "collect", new { bagLetters = Two, code = TestOrders.LaundryCode, occurredAt = DateTimeOffset.UtcNow }).Json();
        await Stop(driver, order, "delivery", "start").Json();
    }

    private async Task<HttpResponseMessage> Stop(HttpClient driver, Guid order, string type, string action, object? body = null) =>
        await driver.Once($"/v1/driver/stops/{await fixture.StopAsync(order, type)}/{action}", body ?? new { occurredAt = DateTimeOffset.UtcNow });

    private async Task<(Guid Id, Guid OrderId)> PaymentOf(Guid order)
    {
        await using var db = fixture.NewDb();
        return (await db.Payments.Where(p => p.OrderId == order).Select(p => p.Id).SingleAsync(), order);
    }

    private static async Task<JsonElement> Prepare(HttpClient admin, DateTimeOffset cutoffAt) =>
        (await admin.Once("/v1/admin/payouts", new { cutoffAt }).Json(HttpStatusCode.Created)).EnumerateArray()
            .Single(p => p.GetProperty("laundryName").GetString() == "En-Nour");

    private static Task<HttpResponseMessage> Pay(HttpClient customer, Guid order, string passcode, string payerPhone = "+22245000000") =>
        customer.Once($"/v1/customer/orders/{order}/payments/bankily", new { payerPhone, passcode });

    private static async Task<List<string?>> Actions(HttpClient client, string path) =>
        [.. (await client.GetAsync(path).Json()).GetProperty("actions").EnumerateArray().Select(a => a.GetString())];

    private static async Task<List<Guid>> Ids(HttpClient admin, string path) =>
        [.. (await admin.GetAsync(path).Json()).GetProperty("items").EnumerateArray().Select(p => p.GetProperty("id").GetGuid())];

    private static int Number(JsonElement json, string name) => json.GetProperty(name).GetInt32();
}
