using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Driver
{
    public Guid UserId { get; set; }

    public string Vehicle { get; set; } = null!;

    public string? Plate { get; set; }

    public bool OnDuty { get; set; }

    public DateTime? DutySince { get; set; }

    public int CashLimit { get; set; }

    public virtual CashHandover? CashHandover { get; set; }

    public virtual ICollection<DriverPosition> DriverPositions { get; set; } = new List<DriverPosition>();

    public virtual ICollection<OrderBag> OrderBags { get; set; } = new List<OrderBag>();

    public virtual ICollection<Payment> Payments { get; set; } = new List<Payment>();

    public virtual ICollection<Stop> Stops { get; set; } = new List<Stop>();

    public virtual User User { get; set; } = null!;

    public virtual ICollection<Zone> Zones { get; set; } = new List<Zone>();
}
