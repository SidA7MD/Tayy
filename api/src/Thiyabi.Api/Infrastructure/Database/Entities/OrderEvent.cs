using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class OrderEvent
{
    public Guid Id { get; set; }

    public Guid OrderId { get; set; }

    public string Type { get; set; } = null!;

    public string? FromStatus { get; set; }

    public string? ToStatus { get; set; }

    public Guid? ActorId { get; set; }

    public string ActorKind { get; set; } = null!;

    public string Data { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual User? Actor { get; set; }

    public virtual Order Order { get; set; } = null!;
}
