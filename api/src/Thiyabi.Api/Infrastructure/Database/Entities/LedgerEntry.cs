using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class LedgerEntry
{
    public Guid Id { get; set; }

    public string Type { get; set; } = null!;

    public Guid SourceId { get; set; }

    public Guid? OrderId { get; set; }

    public string? Memo { get; set; }

    public Guid? CreatedBy { get; set; }

    public DateTime CreatedAt { get; set; }

    public virtual User? CreatedByNavigation { get; set; }

    public virtual ICollection<LedgerLine> LedgerLines { get; set; } = new List<LedgerLine>();

    public virtual Order? Order { get; set; }
}
