using System.Security.Claims;
using System.Text.Json;
using Thiyabi.Api.Infrastructure.Auth;
using Thiyabi.Api.Infrastructure.Database;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.Api.Infrastructure.Audit;

/// <summary>
/// The history of what the team changed, with a name (docs/03-api.md, "Security"). The line is saved with the change or
/// not at all. Never pass a phone, an address, a code or a password.
/// </summary>
public static class Audit
{
    public static void Add(
        ThiyabiDb db, HttpContext http, DateTimeOffset now, string action, string entity, Guid? entityId, object? before, object? after) =>
        db.AuditLogs.Add(new AuditLog
        {
            Id = Guid.CreateVersion7(now),
            ActorId = Sessions.UserId(http.User),
            Action = action,
            Entity = entity,
            EntityId = entityId,
            Before = before is null ? null : JsonSerializer.Serialize(before, JsonSerializerOptions.Web),
            After = after is null ? null : JsonSerializer.Serialize(after, JsonSerializerOptions.Web),
            Ip = http.Connection.RemoteIpAddress,
            CreatedAt = now.UtcDateTime,
        });
}
