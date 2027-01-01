using System;
using System.Collections.Generic;
using NetTopologySuite.Geometries;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Laundry
{
    public Guid Id { get; set; }

    public string NameFr { get; set; } = null!;

    public string NameAr { get; set; } = null!;

    public string Phone { get; set; } = null!;

    public string AddressLine { get; set; } = null!;

    public Point Location { get; set; } = null!;

    public int DailyCapacityPieces { get; set; }

    public bool AcceptingJobs { get; set; }

    public DateOnly? ContractSignedOn { get; set; }

    public string? PayoutPhone { get; set; }

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public virtual ICollection<LaundryPrice> LaundryPrices { get; set; } = new List<LaundryPrice>();

    public virtual ICollection<LaundryUser> LaundryUsers { get; set; } = new List<LaundryUser>();

    public virtual ICollection<Order> Orders { get; set; } = new List<Order>();

    public virtual ICollection<Payout> Payouts { get; set; } = new List<Payout>();
}
