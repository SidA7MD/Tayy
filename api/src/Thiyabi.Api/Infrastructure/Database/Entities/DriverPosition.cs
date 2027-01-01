using System;
using System.Collections.Generic;
using NetTopologySuite.Geometries;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class DriverPosition
{
    public Guid DriverId { get; set; }

    public DateTime RecordedAt { get; set; }

    public Point Location { get; set; } = null!;

    public float? AccuracyM { get; set; }

    public float? Heading { get; set; }

    public float? SpeedMps { get; set; }

    public virtual Driver Driver { get; set; } = null!;
}
