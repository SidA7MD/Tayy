using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class LaundryUser
{
    public Guid UserId { get; set; }

    public Guid LaundryId { get; set; }

    public virtual Laundry Laundry { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
