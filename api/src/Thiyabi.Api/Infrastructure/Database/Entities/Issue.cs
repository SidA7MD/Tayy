using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Issue
{
    public Guid Id { get; set; }

    public long Number { get; set; }

    public Guid OrderId { get; set; }

    public Guid? OpenedBy { get; set; }

    public string Source { get; set; } = null!;

    public string Type { get; set; } = null!;

    public string? Description { get; set; }

    public int? Pieces { get; set; }

    public bool BlocksOrder { get; set; }

    public string Status { get; set; } = null!;

    public string? Resolution { get; set; }

    public int? RefundAmount { get; set; }

    public Guid? AssignedTo { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime? ClosedAt { get; set; }

    public virtual User? AssignedToNavigation { get; set; }

    public virtual User? OpenedByNavigation { get; set; }

    public virtual Order Order { get; set; } = null!;

    public virtual ICollection<StoredFile> Files { get; set; } = new List<StoredFile>();
}
