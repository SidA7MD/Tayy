using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Rounds;
using Thiyabi.Domain;
using IssueRow = Thiyabi.Api.Infrastructure.Database.Entities.Issue;

namespace Thiyabi.Api.Modules.Orders;

/// <summary>A problem on an order, whoever met it. One that blocks puts the order on hold until the team has looked at it.</summary>
public static class OrderIssues
{
    /// <summary>The source of a problem that the API noticed by itself.</summary>
    public const string BySystem = "system";

    public static IssueRow Add(
        ThiyabiDb db, Order order, Actor actor, string type, string description, int? pieces, bool blocks, List<StoredFile> photos,
        DateTimeOffset now, string? source = null)
    {
        var issue = new IssueRow
        {
            Id = Guid.CreateVersion7(now),
            OrderId = order.Id,
            OpenedBy = source is null ? actor.UserId : null,
            Source = source ?? actor.Kind,
            Type = type,
            Description = description,
            Pieces = pieces,
            BlocksOrder = blocks,
            Status = "open",
            CreatedAt = now.UtcDateTime,
            Files = photos,
        };
        db.Issues.Add(issue);
        order.OnHold |= blocks;
        OrderMoves.AddNote(db, order, "issue_opened", actor, now, new { type, blocks });
        return issue;
    }

    /// <summary>What is wrong with a report typed in an app, or null.</summary>
    public static ProblemHttpResult? Check(IssueInput body)
    {
        var errors = new Dictionary<string, string[]>();
        if (body.Type is not ("missing_piece" or "damaged" or "stain" or "wrong_bag" or "late" or "price" or "payment" or "customer_absent" or "behaviour" or "other"))
            errors["type"] = ["unknown"];
        if (body.Description?.Trim().Length is not (>= 1 and <= 1000)) errors["description"] = ["length:1-1000"];
        if (body.Pieces is < 1 or > 500) errors["pieces"] = ["between:1-500"];
        return errors.Count == 0
            ? null
            : Problems.Refuse(StatusCodes.Status400BadRequest, ErrorCodes.ValidationFailed, "Some fields are wrong", errors);
    }

    /// <summary>A delay that the API noticed by itself closes by itself, so it is not one to close by hand.</summary>
    internal static bool IsOpen(IssueRow issue) =>
        issue.Status is "open" or "in_progress" && !(issue.Source == BySystem && issue.Type == "late");

    /// <summary>
    /// The team has looked at it. Sending the order again settles what stopped it and what the driver met at the door; the
    /// button "problem solved" settles everything.
    /// </summary>
    public static Task<int> CloseAsync(ThiyabiDb db, Guid orderId, bool everything, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var at = now.UtcDateTime;
        return db.Issues
            .Where(i => i.OrderId == orderId && (i.Status == "open" || i.Status == "in_progress") && !(i.Source == BySystem && i.Type == "late")
                && (everything || i.BlocksOrder || i.Type == "customer_absent" || (i.Source == ActorKind.Driver && i.Type == "other")))
            .ExecuteUpdateAsync(
                set => set.SetProperty(i => i.Status, "resolved").SetProperty(i => i.Resolution, "none").SetProperty(i => i.ClosedAt, at),
                cancellationToken);
    }

    /// <summary>The open problems of an order for the admin, the oldest first.</summary>
    public static async Task<List<OrderProblem>> OpenAsync(ThiyabiDb db, Guid orderId, CancellationToken cancellationToken)
    {
        var rows = await db.Issues.AsNoTracking()
            .Where(i => i.OrderId == orderId && (i.Status == "open" || i.Status == "in_progress") && !(i.Source == BySystem && i.Type == "late"))
            .OrderBy(i => i.CreatedAt).ThenBy(i => i.Number)
            .Select(i => new { i.Id, i.Number, i.Type, i.Source, i.Description, Photos = i.Files.Count, i.CreatedAt })
            .ToListAsync(cancellationToken);
        return
        [
            .. rows.Select(i =>
            {
                var (reason, note) = Read(i.Description);
                return new OrderProblem(i.Id, i.Number, i.Type, i.Source, reason, note, i.Photos, i.CreatedAt);
            }),
        ];
    }

    /// <summary>"no_answer: I called twice" is a reason the admin translates, and what the driver wrote.</summary>
    internal static (string? Reason, string? Note) Read(string? description)
    {
        var (first, rest) = description?.Split(':', 2) is [var a, .. var b] ? (a, b.FirstOrDefault()?.Trim()) : (null, null);
        return first switch
        {
            null => (null, null),
            "no_code" or "over_estimate" or "wrong_code_offline" or "wrong_laundry_code_offline" => (first, null), // the rest is for the API
            "no_answer" or "absent" or "refused" or "wrong_address" or "laundry_closed" or "bag_mismatch" or "vehicle" or "other" =>
                (first, string.IsNullOrEmpty(rest) ? null : rest),
            _ => (null, description),
        };
    }

    /// <summary>For a row that was just saved: its number comes from the database.</summary>
    public static Issue ToContract(IssueRow issue, Order order) => new(
        issue.Id, issue.Number, order.Code!, issue.Type, issue.Status, issue.Resolution, issue.RefundAmount, issue.CreatedAt);
}
