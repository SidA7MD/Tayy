using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Price
{
    public Guid PriceVersionId { get; set; }

    public Guid CategoryId { get; set; }

    public int CustomerPrice { get; set; }

    public int LaundryPrice { get; set; }

    public virtual GarmentCategory Category { get; set; } = null!;

    public virtual PriceVersion PriceVersion { get; set; } = null!;
}
