using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class CashHandover
{
    public Guid Id { get; set; }

    public Guid DriverId { get; set; }

    public int Declared { get; set; }

    public int? Counted { get; set; }

    public string Status { get; set; } = null!;

    public DateTime DeclaredAt { get; set; }

    public DateTime? ConfirmedAt { get; set; }

    public Guid? ConfirmedBy { get; set; }

    public virtual User? ConfirmedByNavigation { get; set; }

    public virtual Driver Driver { get; set; } = null!;
}
