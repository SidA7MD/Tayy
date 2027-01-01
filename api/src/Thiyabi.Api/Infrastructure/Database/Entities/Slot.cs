using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Slot
{
    public Guid Id { get; set; }

    public DateOnly Day { get; set; }

    public DateTime StartsAt { get; set; }

    public DateTime EndsAt { get; set; }

    public DateTime BookableUntil { get; set; }

    public DateTime ReturnDueAt { get; set; }

    public DateTime LaundryDueAt { get; set; }

    public int Capacity { get; set; }

    public int Reserved { get; set; }

    public bool IsClosed { get; set; }

    public string? ClosedReason { get; set; }

    public virtual ICollection<Order> Orders { get; set; } = new List<Order>();
}
