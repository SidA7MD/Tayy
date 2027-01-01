using System;
using System.Collections.Generic;
using System.Net;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Session
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    public string App { get; set; } = null!;

    public byte[] RefreshTokenHash { get; set; } = null!;

    public Guid? ReplacedBy { get; set; }

    public string? DeviceName { get; set; }

    public IPAddress? Ip { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime LastUsedAt { get; set; }

    public DateTime ExpiresAt { get; set; }

    public DateTime? RevokedAt { get; set; }

    public virtual ICollection<Session> InverseReplacedByNavigation { get; set; } = new List<Session>();

    public virtual Session? ReplacedByNavigation { get; set; }

    public virtual User User { get; set; } = null!;
}
