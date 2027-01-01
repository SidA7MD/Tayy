using System;
using System.Collections.Generic;
using System.Net;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class AuditLog
{
    public Guid Id { get; set; }

    public Guid? ActorId { get; set; }

    public string Action { get; set; } = null!;

    public string Entity { get; set; } = null!;

    public Guid? EntityId { get; set; }

    public string? Before { get; set; }

    public string? After { get; set; }

    public IPAddress? Ip { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual User? Actor { get; set; }
}
