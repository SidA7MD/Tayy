using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class BankilyAttempt
{
    public Guid Id { get; set; }

    public Guid PaymentId { get; set; }

    public string OperationId { get; set; } = null!;

    public string PayerPhone { get; set; } = null!;

    public int Amount { get; set; }

    public string Status { get; set; } = null!;

    public string? ErrorCode { get; set; }

    public string? TransactionId { get; set; }

    public int Checks { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime? ResolvedAt { get; set; }

    public virtual Payment Payment { get; set; } = null!;
}
