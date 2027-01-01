using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class PriceVersion
{
    public Guid Id { get; set; }

    public DateTime EffectiveFrom { get; set; }

    public string? Note { get; set; }

    public Guid? CreatedBy { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual User? CreatedByNavigation { get; set; }

    public virtual ICollection<LaundryPrice> LaundryPrices { get; set; } = new List<LaundryPrice>();

    public virtual ICollection<Order> Orders { get; set; } = new List<Order>();

    public virtual ICollection<Price> Prices { get; set; } = new List<Price>();
}
