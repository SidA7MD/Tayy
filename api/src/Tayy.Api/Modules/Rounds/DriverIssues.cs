using Tayy.Api.Infrastructure.Database;
using Tayy.Api.Infrastructure.Database.Entities;
using Tayy.Api.Modules.Orders;
using Tayy.Domain;
using IssueRow = Tayy.Api.Infrastructure.Database.Entities.Issue;

namespace Tayy.Api.Modules.Rounds;

/// <summary>A problem met on the round.</summary>
public static class DriverIssues
{
    public static IssueRow Add(
        TayyDb db, Order order, Guid driverId, string type, string description, int? pieces, bool blocks, List<StoredFile> photos,
        DateTimeOffset now) =>
        OrderIssues.Add(db, order, new Actor(ActorKind.Driver, driverId), type, description, pieces, blocks, photos, now);
}
