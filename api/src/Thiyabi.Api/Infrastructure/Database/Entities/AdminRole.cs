using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class AdminRole
{
    public Guid UserId { get; set; }

    public string Role { get; set; } = null!;

    public virtual User User { get; set; } = null!;
}
