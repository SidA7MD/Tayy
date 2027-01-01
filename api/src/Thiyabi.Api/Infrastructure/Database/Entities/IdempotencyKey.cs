using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class IdempotencyKey
{
    public Guid UserId { get; set; }

    public Guid Key { get; set; }

    public byte[] RequestHash { get; set; } = null!;

    public int? ResponseCode { get; set; }

    public string? ResponseBody { get; set; }

    public DateTime CreatedAt { get; set; }
}
