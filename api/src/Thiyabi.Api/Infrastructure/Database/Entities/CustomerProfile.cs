using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class CustomerProfile
{
    public Guid UserId { get; set; }

    public Guid? ZoneId { get; set; }

    public string TermsVersion { get; set; } = null!;

    public DateTime TermsAcceptedAt { get; set; }

    public bool PushOrders { get; set; }

    public bool PushOffers { get; set; }

    public virtual User User { get; set; } = null!;

    public virtual Zone? Zone { get; set; }
}
