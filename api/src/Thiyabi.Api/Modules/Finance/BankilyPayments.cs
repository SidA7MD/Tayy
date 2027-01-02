using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Npgsql;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Bankily;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Infrastructure.Idempotency;
using Thiyabi.Api.Modules.LaundryApp;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Api.Modules.Settings;
using Thiyabi.Api.Modules.SignIn;
using Thiyabi.Domain;
using Payment = Thiyabi.Api.Modules.Orders.Payment;
using PaymentRow = Thiyabi.Api.Infrastructure.Database.Entities.Payment;

namespace Thiyabi.Api.Modules.Finance;

/// <summary>Contract: BankilyPayInput. Never log it, never keep the passcode.</summary>
public sealed record BankilyPayInput(string? PayerPhone, string? Passcode)
{
    public override string ToString() => nameof(BankilyPayInput);
}

/// <summary>
/// payWithBankily: the attempt is saved before Bankily is asked, so an answer that never comes is still known. While it is
/// unclear nobody is asked to pay again; the worker asks Bankily what became of it.
/// </summary>
public static class BankilyPayments
{
    /// <summary>After that, a person looks at the statement: "payments to check".</summary>
    public static readonly TimeSpan CheckedFor = TimeSpan.FromHours(1);

    /// <summary>The passcode has four digits: nobody gets to try them all on someone else's number.</summary>
    private const int MostRefusals = 5;

    private static readonly TimeSpan Patience = TimeSpan.FromSeconds(50);

    public static RouteGroupBuilder MapBankilyPayments(this RouteGroupBuilder customerApi)
    {
        customerApi.MapPost("/orders/{orderId:guid}/payments/bankily", Pay).WithName("payWithBankily").WithIdempotency();
        customerApi.MapGet("/payments/{paymentId:guid}", GetPayment).WithName("getPayment");
        return customerApi;
    }

    /// <summary>The price is final when it was counted and the laundry can no longer correct it. An order delivered unpaid can still be paid.</summary>
    public static bool PriceIsFinal(Order order, DateTimeOffset now) =>
        order.CountedAt is { } counted
        && (OrderStatus.IsAtLeast(order.Status, OrderStatus.Ready) || counted + LaundryJobs.Correctable <= now.UtcDateTime);

    /// <summary>Show the button.</summary>
    public static bool MayPay(Order order, SettingValues settings, DateTimeOffset now) =>
        settings.Read("bankilyEnabled", false) && order.Status != OrderStatus.Cancelled && order.PaymentStatus == "unpaid"
        && order.Total > 0 && PriceIsFinal(order, now);

    private static async Task<Results<Created<Payment>, ProblemHttpResult>> Pay(
        Guid orderId, BankilyPayInput body, ClaimsPrincipal user, HttpRequest request, ThiyabiDb db, IBankily bankily, TimeProvider time,
        ILoggerFactory loggers, CancellationToken cancellationToken)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.PayerPhone is null || !CodeEndpoints.Phone().IsMatch(body.PayerPhone)) errors["payerPhone"] = ["mauritanian_phone"];
        if (body.Passcode?.Length is not (>= 4 and <= 8) || !body.Passcode.All(char.IsAsciiDigit)) errors["passcode"] = ["digits:4-8"];
        if (errors.Count > 0)
        {
            return Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
        }

        if (!bankily.IsConfigured || !(await SettingValues.LoadAsync(db, cancellationToken)).Read("bankilyEnabled", false))
        {
            return Down();
        }

        var customerId = Sessions.UserId(user);
        var (started, refusal) = await StartAsync(db, orderId, customerId, body.PayerPhone!, time.GetUtcNow(), cancellationToken);
        if (started is not { } attempt)
        {
            return refusal!;
        }

        // From here the money may move. A customer who closes the app must not leave us without knowing.
        using var patience = new CancellationTokenSource(Patience, time);
        try
        {
            var answer = await bankily.PayAsync(
                attempt.OperationId, body.PayerPhone!, body.Passcode!, attempt.Amount, Rounds.Rounds.LanguageOf(request), patience.Token);
            await SettleAsync(db, attempt.Id, answer, time.GetUtcNow(), CancellationToken.None);
        }
        catch (BankilyDownException e)
        {
            loggers.CreateLogger(typeof(BankilyPayments)).LogWarning(e, "Bankily is down");
            await SettleAsync(db, attempt.Id, new BankilyAnswer(BankilyOutcome.Refused, ErrorCode: "unavailable"), time.GetUtcNow(), CancellationToken.None);
            return Down();
        }
        catch (OperationCanceledException)
        {
            // No answer in time: it stays pending, and the worker asks.
        }

        return TypedResults.Created((string?)null, (await ReadAsync(db, attempt.PaymentId, customerId, CancellationToken.None))!);
    }

    private static async Task<Results<Ok<Payment>, ProblemHttpResult>> GetPayment(
        Guid paymentId, ClaimsPrincipal user, ThiyabiDb db, CancellationToken cancellationToken) =>
        await ReadAsync(db, paymentId, Sessions.UserId(user), cancellationToken) is { } payment
            ? TypedResults.Ok(payment)
            : Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such payment");

    /// <summary>Saves the payment and its attempt, or says why not. The order is locked, so two taps are one payment.</summary>
    private static async Task<(BankilyAttempt? Attempt, ProblemHttpResult? Refusal)> StartAsync(
        ThiyabiDb db, Guid orderId, Guid customerId, string payerPhone, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        if (await OrderMoves.LockAsync(db, orderId, cancellationToken) is not { } order || order.CustomerId != customerId)
        {
            return (null, Problems.Refuse(StatusCodes.Status404NotFound, ErrorCodes.NotFound, "No such order"));
        }

        if (order.PaymentStatus == "pending")
        {
            return (null, Conflict(ErrorCodes.PaymentPending, "Another payment waits for its answer"));
        }

        if (order.PaymentStatus != "unpaid")
        {
            return (null, Conflict(ErrorCodes.AlreadyPaid, "Nothing is left to pay"));
        }

        if (order.Status == OrderStatus.Cancelled || order.Total is not > 0 || !PriceIsFinal(order, now))
        {
            return (null, Conflict(ErrorCodes.NotFinalPrice, "The price is not final"));
        }

        var recently = now.UtcDateTime - CheckedFor;
        if (await db.BankilyAttempts.CountAsync(
            a => a.Payment.OrderId == orderId && a.Status == "failed" && a.CreatedAt > recently, cancellationToken) >= MostRefusals)
        {
            return (null, Problems.Refuse(StatusCodes.Status429TooManyRequests, ErrorCodes.RateLimited, "Too many tries: wait an hour"));
        }

        var payment = new PaymentRow
        {
            Id = Guid.CreateVersion7(now),
            OrderId = orderId,
            Method = "bankily",
            Channel = "in_app",
            Amount = order.Total.Value,
            Status = "pending",
            CreatedAt = now.UtcDateTime,
        };
        var attempt = new BankilyAttempt
        {
            Id = Guid.CreateVersion7(now),
            PaymentId = payment.Id,
            OperationId = $"{order.Code}-{payment.Id.ToString("N")[^12..]}",
            PayerPhone = payerPhone,
            Amount = payment.Amount,
            Status = "unknown",
            CreatedAt = now.UtcDateTime,
        };
        db.Payments.Add(payment);
        db.BankilyAttempts.Add(attempt);
        order.PaymentStatus = "pending";
        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
        return (attempt, null);
    }

    /// <summary>Writes what Bankily said, once. An unclear answer only counts as one more question.</summary>
    public static async Task SettleAsync(ThiyabiDb db, Guid attemptId, BankilyAnswer answer, DateTimeOffset now, CancellationToken cancellationToken)
    {
        db.ChangeTracker.Clear();
        await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);
        var orderId = await db.BankilyAttempts.Where(a => a.Id == attemptId).Select(a => a.Payment.OrderId).SingleAsync(cancellationToken);
        var order = (await OrderMoves.LockAsync(db, orderId, cancellationToken))!;
        var attempt = await db.BankilyAttempts.Include(a => a.Payment).SingleAsync(a => a.Id == attemptId, cancellationToken);
        if (attempt.Status != "unknown" || attempt.Payment.Status != "pending")
        {
            return; // settled before, by the worker or by someone who read the statement
        }

        attempt.ErrorCode = answer.ErrorCode;
        if (answer.Outcome == BankilyOutcome.Unclear)
        {
            attempt.Checks++;
        }
        else
        {
            attempt.Status = answer.Outcome == BankilyOutcome.Paid ? "success" : "failed";
            attempt.TransactionId = answer.TransactionId;
            attempt.ResolvedAt = now.UtcDateTime;
            if (answer.Outcome == BankilyOutcome.Paid)
            {
                await ConfirmAsync(db, order, attempt.Payment, answer.TransactionId ?? attempt.OperationId, null, now, cancellationToken);
            }
            else
            {
                attempt.Payment.Status = "failed";
                order.PaymentStatus = "unpaid";
            }
        }

        await db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);
    }

    /// <summary>The money is there: the payment, the order and the ledger say so together. The caller locked the order and saves.</summary>
    internal static async Task ConfirmAsync(
        ThiyabiDb db, Order order, PaymentRow payment, string? reference, Guid? actorId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        payment.Status = "confirmed";
        payment.ProviderReference ??= reference;
        payment.ConfirmedAt = now.UtcDateTime;
        payment.ConfirmedBy = actorId;
        order.PaymentStatus = "paid";
        order.PaymentMethod = payment.Method;
        await Ledger.PostPaymentAsync(db, order, payment, actorId, now, cancellationToken);
    }

    private static Task<Payment?> ReadAsync(ThiyabiDb db, Guid paymentId, Guid customerId, CancellationToken cancellationToken) =>
        db.Payments.AsNoTracking().Where(p => p.Id == paymentId && p.Order.CustomerId == customerId)
            .Select(p => new Payment(
                p.Id, p.Method, p.Amount, p.Status, p.ProviderReference,
                p.BankilyAttempts.Where(a => a.Status == "failed").Select(a => a.ErrorCode).FirstOrDefault(), p.CreatedAt))
            .SingleOrDefaultAsync(cancellationToken);

    private static ProblemHttpResult Down() =>
        Problems.Refuse(StatusCodes.Status503ServiceUnavailable, ErrorCodes.BankilyUnavailable, "Bankily does not answer");

    private static ProblemHttpResult Conflict(string code, string title) => Problems.Refuse(StatusCodes.Status409Conflict, code, title);
}

/// <summary>Every minute, in the worker, for an hour: asks Bankily about the payments that are still unclear.</summary>
public sealed class BankilyCheckJob(IServiceScopeFactory scopes, TimeProvider time, ILogger<BankilyCheckJob> logger) : BackgroundService
{
    private static readonly TimeSpan Every = TimeSpan.FromMinutes(1);

    /// <summary>How many were asked about. A payment that was just sent is left to the request that sent it.</summary>
    public static async Task<int> CheckAsync(ThiyabiDb db, IBankily bankily, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var (from, until) = (now.UtcDateTime - BankilyPayments.CheckedFor, now.UtcDateTime - Every);
        var waiting = await db.BankilyAttempts.AsNoTracking()
            .Where(a => a.Status == "unknown" && a.CreatedAt > from && a.CreatedAt <= until)
            .OrderBy(a => a.CreatedAt).Select(a => new { a.Id, a.OperationId }).ToListAsync(cancellationToken);
        foreach (var attempt in waiting)
        {
            await BankilyPayments.SettleAsync(db, attempt.Id, await bankily.CheckAsync(attempt.OperationId, cancellationToken), now, cancellationToken);
        }

        return waiting.Count;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Every, time);
        while (await timer.WaitForNextTickAsync(stoppingToken))
        {
            try
            {
                await using var scope = scopes.CreateAsyncScope();
                await CheckAsync(
                    scope.ServiceProvider.GetRequiredService<ThiyabiDb>(), scope.ServiceProvider.GetRequiredService<IBankily>(),
                    time.GetUtcNow(), stoppingToken);
            }
            catch (Exception e) when (!stoppingToken.IsCancellationRequested)
            {
                logger.LogError(e, "Bankily payments were not checked");
            }
        }
    }
}
