using Microsoft.AspNetCore.Http.HttpResults;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Infrastructure.Errors;
using Thiyabi.Api.Modules.Rounds;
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

    /// <summary>For a row that was just saved: its number comes from the database.</summary>
    public static Issue ToContract(IssueRow issue, Order order) => new(
        issue.Id, issue.Number, order.Code!, issue.Type, issue.Status, issue.Resolution, issue.RefundAmount, issue.CreatedAt);
}
