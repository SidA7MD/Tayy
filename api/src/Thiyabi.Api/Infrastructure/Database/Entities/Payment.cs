using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Payment
{
    public Guid Id { get; set; }

    public Guid OrderId { get; set; }

    public string Method { get; set; } = null!;

    public string Channel { get; set; } = null!;

    public int Amount { get; set; }

    public string Status { get; set; } = null!;

    public Guid? CollectedBy { get; set; }

    public string? ProviderReference { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime? ConfirmedAt { get; set; }

    public Guid? ConfirmedBy { get; set; }

    public virtual ICollection<BankilyAttempt> BankilyAttempts { get; set; } = new List<BankilyAttempt>();

    public virtual Driver? CollectedByNavigation { get; set; }

    public virtual User? ConfirmedByNavigation { get; set; }

    public virtual Order Order { get; set; } = null!;
}
