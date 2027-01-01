using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Payout
{
    public Guid Id { get; set; }

    public Guid LaundryId { get; set; }

    public DateTime CutoffAt { get; set; }

    public int Amount { get; set; }

    public string Status { get; set; } = null!;

    public string? Reference { get; set; }

    public DateTime? PaidAt { get; set; }

    public Guid? PaidBy { get; set; }

    public virtual Laundry Laundry { get; set; } = null!;

    public virtual User? PaidByNavigation { get; set; }

    public virtual ICollection<PayoutOrder> PayoutOrders { get; set; } = new List<PayoutOrder>();
}
