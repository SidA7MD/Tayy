using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Outbox
{
    public Guid Id { get; set; }

    public string Type { get; set; } = null!;

    public string Payload { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime RunAfter { get; set; }

    public int Attempts { get; set; }

    public DateTime? DoneAt { get; set; }

    public string? LastError { get; set; }
}
