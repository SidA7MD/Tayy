using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class LedgerAccount
{
    public Guid Id { get; set; }

    public string Code { get; set; } = null!;

    public string Kind { get; set; } = null!;

    public Guid? OwnerId { get; set; }

    public virtual ICollection<LedgerLine> LedgerLines { get; set; } = new List<LedgerLine>();
}
