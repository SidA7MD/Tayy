using System.Globalization;
using System.Text;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Audit;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.Rounds;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>Contract: FinanceSummary. The first part is the period, from cashWithDrivers on it is now.</summary>
public sealed record FinanceSummary(
    DateOnly From, DateOnly To, int Orders, int Revenue, int LaundryCost, int Refunds, int CashShortage, int Margin,
    int CashWithDrivers, int CashAtOffice, int BankilyBalance, int OwedToLaundries);

/// <summary>Contract: DepositInput.</summary>
public sealed record DepositInput(int? Amount, string? Reference);

/// <summary>Contract: Deposit.</summary>
public sealed record Deposit(int Amount, string Reference, int CashAtOffice, DateTime At);

/// <summary>getFinance, recordDeposit and exportFinance: every number is added up from the ledger.</summary>
public static class FinanceEndpoints
{
    private const int MostDays = 366;

    internal sealed record Period(int Orders, int Revenue, int LaundryCost, int Refunds, int CashShortage);

    internal sealed record Balances(int CashWithDrivers, int CashAtOffice, int Bankily, int OwedToLaundries);

    internal sealed record ExportRow(
        DateTime At, string Type, string? OrderCode, string? Owner, string? Memo, string? CreatedBy, int CashOffice, int CashDrivers, int Bankily,
        int Receivable, int Laundries, int Revenue, int LaundryCost, int Claims, int CashShortage);

    public static RouteGroupBuilder MapFinance(this RouteGroupBuilder adminApi)
    {
        adminApi.MapGet("/finance/summary", GetFinance).WithName("getFinance").RequirePermission(Permissions.FinanceConfirm);
        adminApi.MapPost("/finance/deposits", RecordDeposit).WithName("recordDeposit").RequirePermission(Permissions.FinanceConfirm).WithIdempotency();
        adminApi.MapGet("/finance/export", ExportFinance).WithName("exportFinance").RequirePermission(Permissions.FinanceConfirm);
        return adminApi;
    }

    private static async Task<Results<Ok<FinanceSummary>, ProblemHttpResult>> GetFinance(
        DateOnly? from, DateOnly? to, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (PeriodOf(from, to, time) is not var (first, last, start, end))
        {
            return Invalid();
        }

        var period = (await db.Database.SqlQuery<Period>($"""
            select (select count(*) from orders where status = 'delivered' and delivered_at >= {start} and delivered_at < {end})::int as "Orders",
                   coalesce(-sum(l.amount) filter (where a.code = 'revenue'), 0)::int as "Revenue",
                   coalesce(sum(l.amount) filter (where a.code = 'laundry_cost'), 0)::int as "LaundryCost",
                   coalesce(sum(l.amount) filter (where a.code = 'claims'), 0)::int as "Refunds",
                   coalesce(sum(l.amount) filter (where a.code = 'cash_shortage'), 0)::int as "CashShortage"
            from ledger_entries e
            join ledger_lines l on l.entry_id = e.id
            join ledger_accounts a on a.id = l.account_id
            where e.created_at >= {start} and e.created_at < {end}
            """).ToListAsync(cancellationToken)).Single();
        var now = (await db.Database.SqlQuery<Balances>($"""
            select coalesce(sum(l.amount) filter (where a.code like 'cash:driver:%'), 0)::int as "CashWithDrivers",
                   coalesce(sum(l.amount) filter (where a.code = 'cash:office'), 0)::int as "CashAtOffice",
                   coalesce(sum(l.amount) filter (where a.code = 'bankily'), 0)::int as "Bankily",
                   coalesce(-sum(l.amount) filter (where a.code like 'payable:laundry:%'), 0)::int as "OwedToLaundries"
            from ledger_lines l
            join ledger_accounts a on a.id = l.account_id
            """).ToListAsync(cancellationToken)).Single();
        return TypedResults.Ok(new FinanceSummary(
            first, last, period.Orders, period.Revenue, period.LaundryCost, period.Refunds, period.CashShortage,
            period.Revenue - period.LaundryCost - period.Refunds - period.CashShortage,
            now.CashWithDrivers, now.CashAtOffice, now.Bankily, now.OwedToLaundries));
    }

    /// <summary>The cash that drivers hand over is put on Bankily by hand; this records it. Never more than the office has.</summary>
    private static async Task<Results<Created<Deposit>, ProblemHttpResult>> RecordDeposit(
        DepositInput body, HttpContext http, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        var reference = body.Reference?.Trim();
        var errors = new Dictionary<string, string[]>();
        if (body.Amount is not > 0) errors["amount"] = ["at_least:1"];
        if (reference?.Length is not (>= 1 and <= 60)) errors["reference"] = ["length:1-60"];
        if (errors.Count > 0)
        {
            return Invalid(errors);
        }

        var now = time.GetUtcNow();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        // Two people who record a deposit at once wait for each other.
        await db.Database.ExecuteSqlAsync($"select 1 from ledger_accounts where code = 'cash:office' for update", cancellationToken);
        var held = (await db.Database.SqlQuery<int>($"""
            select coalesce(sum(l.amount), 0)::int as "Value"
            from ledger_lines l join ledger_accounts a on a.id = l.account_id where a.code = 'cash:office'
            """).ToListAsync(cancellationToken)).Single();
        if (body.Amount > held)
        {
            return Invalid(new() { ["amount"] = [$"at_most:{Math.Max(held, 0)}"] });
        }

        var amount = body.Amount!.Value;
        await Ledger.PostDepositAsync(db, amount, reference!, Sessions.UserId(http.User), now, cancellationToken);
        Audit.Add(db, http, now, "cash.deposited", "ledger", null, new { cashAtOffice = held }, new { cashAtOffice = held - amount, reference });
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return TypedResults.Created((string?)null, new Deposit(amount, reference!, held - amount, now.UtcDateTime));
    }

    /// <summary>
    /// One line for each entry and one column for each account; the columns of a line add up to zero. Semicolons and the mark at
    /// the start let Excel in French open it with the Arabic names.
    /// </summary>
    private static async Task<Results<FileContentHttpResult, ProblemHttpResult>> ExportFinance(
        DateOnly? from, DateOnly? to, ThiyabiDb db, TimeProvider time, CancellationToken cancellationToken)
    {
        if (PeriodOf(from, to, time) is not var (first, last, start, end))
        {
            return Invalid();
        }

        var rows = await db.Database.SqlQuery<ExportRow>($"""
            select e.created_at as "At", e.type as "Type", o.code as "OrderCode",
                   max(case when a.kind = 'liability' then ly.name_fr when a.code like 'cash:driver:%' then d.full_name end) as "Owner",
                   e.memo as "Memo", u.full_name as "CreatedBy",
                   coalesce(sum(l.amount) filter (where a.code = 'cash:office'), 0)::int as "CashOffice",
                   coalesce(sum(l.amount) filter (where a.code like 'cash:driver:%'), 0)::int as "CashDrivers",
                   coalesce(sum(l.amount) filter (where a.code = 'bankily'), 0)::int as "Bankily",
                   coalesce(sum(l.amount) filter (where a.code = 'receivable'), 0)::int as "Receivable",
                   coalesce(sum(l.amount) filter (where a.code like 'payable:laundry:%'), 0)::int as "Laundries",
                   coalesce(sum(l.amount) filter (where a.code = 'revenue'), 0)::int as "Revenue",
                   coalesce(sum(l.amount) filter (where a.code = 'laundry_cost'), 0)::int as "LaundryCost",
                   coalesce(sum(l.amount) filter (where a.code = 'claims'), 0)::int as "Claims",
                   coalesce(sum(l.amount) filter (where a.code = 'cash_shortage'), 0)::int as "CashShortage"
            from ledger_entries e
            join ledger_lines l on l.entry_id = e.id
            join ledger_accounts a on a.id = l.account_id
            left join orders o on o.id = e.order_id
            left join users u on u.id = e.created_by
            left join users d on d.id = a.owner_id
            left join laundries ly on ly.id = a.owner_id
            where e.created_at >= {start} and e.created_at < {end}
            group by e.id, o.code, u.full_name
            order by e.created_at, e.id
            """).ToListAsync(cancellationToken);
        var csv = new StringBuilder("date;type;commande;tiers;libelle;par;caisse_bureau;caisse_livreurs;bankily;clients;laveries;ventes;cout_laveries;remboursements;ecarts_caisse\r\n");
        foreach (var r in rows)
        {
            csv.Append(r.At.ToString("yyyy-MM-dd HH:mm", CultureInfo.InvariantCulture));
            foreach (var text in new[] { r.Type, r.OrderCode, r.Owner, r.Memo, r.CreatedBy })
            {
                csv.Append(';').Append(Cell(text));
            }

            foreach (var amount in new[] { r.CashOffice, r.CashDrivers, r.Bankily, r.Receivable, r.Laundries, r.Revenue, r.LaundryCost, r.Claims, r.CashShortage })
            {
                csv.Append(';').Append(amount.ToString(CultureInfo.InvariantCulture));
            }

            csv.Append("\r\n");
        }

        byte[] content = [.. Encoding.UTF8.Preamble, .. Encoding.UTF8.GetBytes(csv.ToString())];
        return TypedResults.File(content, "text/csv; charset=utf-8", $"thiyabi-{first:yyyy-MM-dd}-{last:yyyy-MM-dd}.csv");
    }

    /// <summary>A name that starts like a formula must stay a name when Excel opens it.</summary>
    internal static string Cell(string? text)
    {
        if (string.IsNullOrEmpty(text))
        {
            return "";
        }

        var safe = text[0] is '=' or '+' or '-' or '@' or '\t' or '\r' ? "'" + text : text;
        return safe.AsSpan().IndexOfAny(";\"\r\n") >= 0 ? $"\"{safe.Replace("\"", "\"\"", StringComparison.Ordinal)}\"" : safe;
    }

    /// <summary>From the first of this month until today when nothing is asked.</summary>
    private static (DateOnly First, DateOnly Last, DateTime Start, DateTime End)? PeriodOf(DateOnly? from, DateOnly? to, TimeProvider time)
    {
        var today = RoundPlanner.Today(time.GetUtcNow());
        var last = to ?? (from > today ? from.Value : today);
        var first = from ?? new DateOnly(last.Year, last.Month, 1);
        return first > last || last.DayNumber - first.DayNumber >= MostDays || last.Year > 2100
            ? null
            : (first, last, first.ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc), last.AddDays(1).ToDateTime(TimeOnly.MinValue, DateTimeKind.Utc));
    }

    private static ProblemHttpResult Invalid() => Invalid(new() { ["to"] = ["period"] });

    private static ProblemHttpResult Invalid(Dictionary<string, string[]> errors) =>
        Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
}
