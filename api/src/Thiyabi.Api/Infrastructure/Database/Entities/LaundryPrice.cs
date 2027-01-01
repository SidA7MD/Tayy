using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class LaundryPrice
{
    public Guid PriceVersionId { get; set; }

    public Guid LaundryId { get; set; }

    public Guid CategoryId { get; set; }

    public int LaundryPrice1 { get; set; }

    public virtual GarmentCategory Category { get; set; } = null!;

    public virtual Laundry Laundry { get; set; } = null!;

    public virtual PriceVersion PriceVersion { get; set; } = null!;
}
