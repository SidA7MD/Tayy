using System;
using System.Collections.Generic;
using System.Net;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class OtpChallenge
{
    public Guid Id { get; set; }

    public string Phone { get; set; } = null!;

    public string Purpose { get; set; } = null!;

    public string Channel { get; set; } = null!;

    public string? ProviderMessageId { get; set; }

    public int CodeLength { get; set; }

    public int Attempts { get; set; }

    public int MaxAttempts { get; set; }

    public DateTime ResendAfter { get; set; }

    public DateTime ExpiresAt { get; set; }

    public DateTime? ConsumedAt { get; set; }

    public IPAddress? Ip { get; set; }

    public DateTime CreatedAt { get; set; }
}
