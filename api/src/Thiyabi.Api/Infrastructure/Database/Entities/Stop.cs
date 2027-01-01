using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Stop
{
    public Guid Id { get; set; }

    public Guid OrderId { get; set; }

    public Guid DriverId { get; set; }

    public string Type { get; set; } = null!;

    public DateOnly Day { get; set; }

    public int Position { get; set; }

    public string Status { get; set; } = null!;

    public DateTime? WindowFrom { get; set; }

    public DateTime? WindowTo { get; set; }

    public DateTime? StartedAt { get; set; }

    public DateTime? ArrivedAt { get; set; }

    public DateTime? FinishedAt { get; set; }

    public string? FailReason { get; set; }

    public string? Note { get; set; }

    public int Attempt { get; set; }

    public virtual Driver Driver { get; set; } = null!;

    public virtual Order Order { get; set; } = null!;
}
