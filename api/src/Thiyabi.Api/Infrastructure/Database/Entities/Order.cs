using System;
using System.Collections.Generic;
using NetTopologySuite.Geometries;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Order
{
    public Guid Id { get; set; }

    public long Number { get; set; }

    public string? Code { get; set; }

    public Guid CustomerId { get; set; }

    public string Source { get; set; } = null!;

    public string Status { get; set; } = null!;

    public bool OnHold { get; set; }

    public int DeclaredBags { get; set; }

    public bool SeparateWhites { get; set; }

    public bool LightStarch { get; set; }

    public string? CustomerNote { get; set; }

    public Guid SlotId { get; set; }

    public DateTime PickupFrom { get; set; }

    public DateTime PickupTo { get; set; }

    public DateTime LaundryDueAt { get; set; }

    public DateTime ReturnDueAt { get; set; }

    public string ContactName { get; set; } = null!;

    public string ContactPhone { get; set; } = null!;

    public Guid ZoneId { get; set; }

    public string AddressLabel { get; set; } = null!;

    public string AddressLine { get; set; } = null!;

    public string? DriverNote { get; set; }

    public Point Location { get; set; } = null!;

    public Guid? LaundryId { get; set; }

    public Guid PriceVersionId { get; set; }

    public int? EstimatedTotal { get; set; }

    public int? ItemsTotal { get; set; }

    public int DeliveryFee { get; set; }

    public int Discount { get; set; }

    public int Adjustment { get; set; }

    public int? Total { get; set; }

    public int? LaundryCost { get; set; }

    public string PaymentMethod { get; set; } = null!;

    public string PaymentStatus { get; set; } = null!;

    public string PickupCode { get; set; } = null!;

    public string LaundryCode { get; set; } = null!;

    public DateTime PlacedAt { get; set; }

    public DateTime? DispatchedAt { get; set; }

    public DateTime? PickedUpAt { get; set; }

    public DateTime? AtLaundryAt { get; set; }

    public DateTime? CountedAt { get; set; }

    public DateTime? ReadyAt { get; set; }

    public DateTime? OutAt { get; set; }

    public DateTime? DeliveredAt { get; set; }

    public DateTime? ConfirmedAt { get; set; }

    public DateTime? CancelledAt { get; set; }

    public Guid? CancelledBy { get; set; }

    public string? CancelReason { get; set; }

    public virtual User? CancelledByNavigation { get; set; }

    public virtual User Customer { get; set; } = null!;

    public virtual ICollection<Issue> Issues { get; set; } = new List<Issue>();

    public virtual Laundry? Laundry { get; set; }

    public virtual ICollection<LedgerEntry> LedgerEntries { get; set; } = new List<LedgerEntry>();

    public virtual ICollection<Notification> Notifications { get; set; } = new List<Notification>();

    public virtual ICollection<OrderBag> OrderBags { get; set; } = new List<OrderBag>();

    public virtual ICollection<OrderEvent> OrderEvents { get; set; } = new List<OrderEvent>();

    public virtual ICollection<OrderItem> OrderItems { get; set; } = new List<OrderItem>();

    public virtual ICollection<Payment> Payments { get; set; } = new List<Payment>();

    public virtual PayoutOrder? PayoutOrder { get; set; }

    public virtual PriceVersion PriceVersion { get; set; } = null!;

    public virtual Rating? Rating { get; set; }

    public virtual Slot Slot { get; set; } = null!;

    public virtual ICollection<Stop> Stops { get; set; } = new List<Stop>();

    public virtual Zone Zone { get; set; } = null!;
}
