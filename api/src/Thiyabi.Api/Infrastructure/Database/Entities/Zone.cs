using System;
using System.Collections.Generic;
using NetTopologySuite.Geometries;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class Zone
{
    public Guid Id { get; set; }

    public string Code { get; set; } = null!;

    public string NameAr { get; set; } = null!;

    public string NameFr { get; set; } = null!;

    public MultiPolygon? Area { get; set; }

    public bool IsOpen { get; set; }

    public int Sort { get; set; }

    public virtual ICollection<Address> Addresses { get; set; } = new List<Address>();

    public virtual ICollection<CustomerProfile> CustomerProfiles { get; set; } = new List<CustomerProfile>();

    public virtual ICollection<Order> Orders { get; set; } = new List<Order>();

    public virtual ICollection<Driver> Drivers { get; set; } = new List<Driver>();
}
