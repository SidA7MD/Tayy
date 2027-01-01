using System;
using System.Collections.Generic;

namespace Thiyabi.Api.Infrastructure.Database.Entities;

public partial class User
{
    public Guid Id { get; set; }

    public string Kind { get; set; } = null!;

    public string FullName { get; set; } = null!;

    public string? Phone { get; set; }

    public string? Email { get; set; }

    public string Locale { get; set; } = null!;

    public string Status { get; set; } = null!;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public DateTime? DeletedAt { get; set; }

    public virtual Address? Address { get; set; }

    public virtual AdminRole? AdminRole { get; set; }

    public virtual ICollection<AppSetting> AppSettings { get; set; } = new List<AppSetting>();

    public virtual ICollection<AuditLog> AuditLogs { get; set; } = new List<AuditLog>();

    public virtual ICollection<CashHandover> CashHandovers { get; set; } = new List<CashHandover>();

    public virtual Credential? Credential { get; set; }

    public virtual CustomerProfile? CustomerProfile { get; set; }

    public virtual ICollection<Device> Devices { get; set; } = new List<Device>();

    public virtual Driver? Driver { get; set; }

    public virtual ICollection<StoredFile> Files { get; set; } = new List<StoredFile>();

    public virtual ICollection<Issue> IssueAssignedToNavigations { get; set; } = new List<Issue>();

    public virtual ICollection<Issue> IssueOpenedByNavigations { get; set; } = new List<Issue>();

    public virtual LaundryUser? LaundryUser { get; set; }

    public virtual ICollection<LedgerEntry> LedgerEntries { get; set; } = new List<LedgerEntry>();

    public virtual ICollection<Notification> Notifications { get; set; } = new List<Notification>();

    public virtual ICollection<Order> OrderCancelledByNavigations { get; set; } = new List<Order>();

    public virtual ICollection<Order> OrderCustomers { get; set; } = new List<Order>();

    public virtual ICollection<OrderEvent> OrderEvents { get; set; } = new List<OrderEvent>();

    public virtual ICollection<Payment> Payments { get; set; } = new List<Payment>();

    public virtual ICollection<Payout> Payouts { get; set; } = new List<Payout>();

    public virtual ICollection<PriceVersion> PriceVersions { get; set; } = new List<PriceVersion>();

    public virtual ICollection<Session> Sessions { get; set; } = new List<Session>();
}
