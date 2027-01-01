using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Database.Entities;
using Tayy.Api.Modules.Orders;
using Tayy.Domain;
using IssueRow = Tayy.Api.Infrastructure.Database.Entities.Issue;

namespace Tayy.Api.Modules.Rounds;

/// <summary>A problem met on the round. One that blocks puts the order on hold until the team has looked at it.</summary>
public static class DriverIssues
{
    public static IssueRow Add(
        TayyDb db, Order order, Guid driverId, string type, string description, int? pieces, bool blocks, List<StoredFile> photos,
        DateTimeOffset now)
    {
        var issue = new IssueRow
        {
            Id = Guid.CreateVersion7(now),
            OrderId = order.Id,
            OpenedBy = driverId,
            Source = ActorKind.Driver,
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
        OrderMoves.AddNote(db, order, "issue_opened", new Actor(ActorKind.Driver, driverId), now, new { type, blocks });
        return issue;
    }
}
