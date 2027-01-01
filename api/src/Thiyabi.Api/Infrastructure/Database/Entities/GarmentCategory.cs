using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class GarmentCategory
{
    public Guid Id { get; set; }

    public string Code { get; set; } = null!;

    public string NameAr { get; set; } = null!;

    public string NameFr { get; set; } = null!;

    public string Icon { get; set; } = null!;

    public int Sort { get; set; }

    public bool IsActive { get; set; }

    public virtual ICollection<LaundryPrice> LaundryPrices { get; set; } = new List<LaundryPrice>();

    public virtual ICollection<OrderItem> OrderItems { get; set; } = new List<OrderItem>();

    public virtual ICollection<Price> Prices { get; set; } = new List<Price>();
}
