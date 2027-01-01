using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class PayoutOrder
{
    public Guid PayoutId { get; set; }

    public Guid OrderId { get; set; }

    public int Amount { get; set; }

    public virtual Order Order { get; set; } = null!;

    public virtual Payout Payout { get; set; } = null!;
}
