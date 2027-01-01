using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Device
{
    public Guid Id { get; set; }

    public Guid UserId { get; set; }

    public string App { get; set; } = null!;

    public string Platform { get; set; } = null!;

    public string PushToken { get; set; } = null!;

    public string AppVersion { get; set; } = null!;

    public string Locale { get; set; } = null!;

    public DateTime LastSeenAt { get; set; }

    public virtual User User { get; set; } = null!;
}
