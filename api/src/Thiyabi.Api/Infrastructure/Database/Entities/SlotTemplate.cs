using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class SlotTemplate
{
    public Guid Id { get; set; }

    public int Weekday { get; set; }

    public TimeOnly StartsAt { get; set; }

    public TimeOnly EndsAt { get; set; }

    public int Capacity { get; set; }

    public int CutoffMinutes { get; set; }

    public int ReturnDays { get; set; }

    public TimeOnly ReturnBy { get; set; }

    public TimeOnly LaundryReadyBy { get; set; }

    public bool IsActive { get; set; }
}
