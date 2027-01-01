using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class OrderBag
{
    public Guid OrderId { get; set; }

    public char Letter { get; set; }

    public string HeldBy { get; set; } = null!;

    public DateTime SealedAt { get; set; }

    public Guid? SealedBy { get; set; }

    public virtual Order Order { get; set; } = null!;

    public virtual Driver? SealedByNavigation { get; set; }
}
