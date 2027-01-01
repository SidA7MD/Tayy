using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Credential
{
    public Guid UserId { get; set; }

    public string SecretHash { get; set; } = null!;

    public bool MustChange { get; set; }

    public int FailedAttempts { get; set; }

    public DateTime? LockedUntil { get; set; }

    public byte[]? TotpSecret { get; set; }

    public DateTime? TotpConfirmedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public virtual User User { get; set; } = null!;
}
