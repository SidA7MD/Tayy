using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;
using Thiyabi.Api.Modules.Orders;
using Thiyabi.Domain;
using IssueRow = Thiyabi.Api.Infrastructure.Database.Entities.Issue;

namespace Thiyabi.Api.Modules.Rounds;

/// <summary>A problem met on the round.</summary>
public static class DriverIssues
{
    public static IssueRow Add(
        ThiyabiDb db, Order order, Guid driverId, string type, string description, int? pieces, bool blocks, List<StoredFile> photos,
        DateTimeOffset now) =>
        OrderIssues.Add(db, order, new Actor(ActorKind.Driver, driverId), type, description, pieces, blocks, photos, now);
}
