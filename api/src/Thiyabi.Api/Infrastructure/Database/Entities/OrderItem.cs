using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class OrderItem
{
    public Guid OrderId { get; set; }

    public string Kind { get; set; } = null!;

    public Guid CategoryId { get; set; }

    public int Quantity { get; set; }

    public int CustomerUnitPrice { get; set; }

    public int LaundryUnitPrice { get; set; }

    public virtual GarmentCategory Category { get; set; } = null!;

    public virtual Order Order { get; set; } = null!;
}
