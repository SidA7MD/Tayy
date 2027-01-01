using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class LedgerLine
{
    public Guid EntryId { get; set; }

    public Guid AccountId { get; set; }

    public int Amount { get; set; }

    public virtual LedgerAccount Account { get; set; } = null!;

    public virtual LedgerEntry Entry { get; set; } = null!;
}
