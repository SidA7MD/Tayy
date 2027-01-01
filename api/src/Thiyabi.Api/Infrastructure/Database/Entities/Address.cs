using System;
using System.Collections.Generic;
using NetTopologySuite.Geometries;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Address
{
    public Guid Id { get; set; }

    public Guid CustomerId { get; set; }

    public string Kind { get; set; } = null!;

    public string Label { get; set; } = null!;

    public Guid ZoneId { get; set; }

    public string Line { get; set; } = null!;

    public string? DriverNote { get; set; }

    public Point Location { get; set; } = null!;

    public bool IsDefault { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime? DeletedAt { get; set; }

    public virtual User Customer { get; set; } = null!;

    public virtual Zone Zone { get; set; } = null!;
}
