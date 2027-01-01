using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;
using Thiyabi.Api.Infrastructure.Database.Entities;

namespace Thiyabi.Api.Infrastructure.Database;

public partial class ThiyabiDb : DbContext
{
    public ThiyabiDb(DbContextOptions<ThiyabiDb> options)
        : base(options)
    {
    }

    public virtual DbSet<Address> Addresses { get; set; }

    public virtual DbSet<AdminRole> AdminRoles { get; set; }

    public virtual DbSet<AppSetting> AppSettings { get; set; }

    public virtual DbSet<AuditLog> AuditLogs { get; set; }

    public virtual DbSet<BankilyAttempt> BankilyAttempts { get; set; }

    public virtual DbSet<CashHandover> CashHandovers { get; set; }

    public virtual DbSet<Credential> Credentials { get; set; }

    public virtual DbSet<CustomerProfile> CustomerProfiles { get; set; }

    public virtual DbSet<Device> Devices { get; set; }

    public virtual DbSet<Driver> Drivers { get; set; }

    public virtual DbSet<DriverPosition> DriverPositions { get; set; }

    public virtual DbSet<StoredFile> Files { get; set; }

    public virtual DbSet<GarmentCategory> GarmentCategories { get; set; }

    public virtual DbSet<IdempotencyKey> IdempotencyKeys { get; set; }

    public virtual DbSet<Issue> Issues { get; set; }

    public virtual DbSet<Laundry> Laundries { get; set; }

    public virtual DbSet<LaundryPrice> LaundryPrices { get; set; }

    public virtual DbSet<LaundryUser> LaundryUsers { get; set; }

    public virtual DbSet<LedgerAccount> LedgerAccounts { get; set; }

    public virtual DbSet<LedgerEntry> LedgerEntries { get; set; }

    public virtual DbSet<LedgerLine> LedgerLines { get; set; }

    public virtual DbSet<Notification> Notifications { get; set; }

    public virtual DbSet<Order> Orders { get; set; }

    public virtual DbSet<OrderBag> OrderBags { get; set; }

    public virtual DbSet<OrderEvent> OrderEvents { get; set; }

    public virtual DbSet<OrderItem> OrderItems { get; set; }

    public virtual DbSet<OtpChallenge> OtpChallenges { get; set; }

    public virtual DbSet<Outbox> Outboxes { get; set; }

    public virtual DbSet<Payment> Payments { get; set; }

    public virtual DbSet<Payout> Payouts { get; set; }

    public virtual DbSet<PayoutOrder> PayoutOrders { get; set; }

    public virtual DbSet<Price> Prices { get; set; }

    public virtual DbSet<PriceVersion> PriceVersions { get; set; }

    public virtual DbSet<Rating> Ratings { get; set; }

    public virtual DbSet<Session> Sessions { get; set; }

    public virtual DbSet<Slot> Slots { get; set; }

    public virtual DbSet<SlotTemplate> SlotTemplates { get; set; }

    public virtual DbSet<Stop> Stops { get; set; }

    public virtual DbSet<User> Users { get; set; }

    public virtual DbSet<Zone> Zones { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder
            .HasPostgresExtension("citext")
            .HasPostgresExtension("pg_trgm")
            .HasPostgresExtension("postgis");

        modelBuilder.Entity<Address>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("addresses_pkey");

            entity.ToTable("addresses");

            entity.HasIndex(e => e.CustomerId, "ux_addresses_default")
                .IsUnique()
                .HasFilter("(is_default AND (deleted_at IS NULL))");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.CustomerId).HasColumnName("customer_id");
            entity.Property(e => e.DeletedAt).HasColumnName("deleted_at");
            entity.Property(e => e.DriverNote).HasColumnName("driver_note");
            entity.Property(e => e.IsDefault).HasColumnName("is_default");
            entity.Property(e => e.Kind)
                .HasDefaultValueSql("'home'::text")
                .HasColumnName("kind");
            entity.Property(e => e.Label).HasColumnName("label");
            entity.Property(e => e.Line).HasColumnName("line");
            entity.Property(e => e.Location)
                .HasColumnType("geography(Point,4326)")
                .HasColumnName("location");
            entity.Property(e => e.ZoneId).HasColumnName("zone_id");

            entity.HasOne(d => d.Customer).WithOne(p => p.Address)
                .HasForeignKey<Address>(d => d.CustomerId)
                .HasConstraintName("addresses_customer_id_fkey");

            entity.HasOne(d => d.Zone).WithMany(p => p.Addresses)
                .HasForeignKey(d => d.ZoneId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("addresses_zone_id_fkey");
        });

        modelBuilder.Entity<AdminRole>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("admin_roles_pkey");

            entity.ToTable("admin_roles");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.Role).HasColumnName("role");

            entity.HasOne(d => d.User).WithOne(p => p.AdminRole)
                .HasForeignKey<AdminRole>(d => d.UserId)
                .HasConstraintName("admin_roles_user_id_fkey");
        });

        modelBuilder.Entity<AppSetting>(entity =>
        {
            entity.HasKey(e => e.Key).HasName("app_settings_pkey");

            entity.ToTable("app_settings");

            entity.Property(e => e.Key).HasColumnName("key");
            entity.Property(e => e.UpdatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("updated_at");
            entity.Property(e => e.UpdatedBy).HasColumnName("updated_by");
            entity.Property(e => e.Value)
                .HasColumnType("jsonb")
                .HasColumnName("value");

            entity.HasOne(d => d.UpdatedByNavigation).WithMany(p => p.AppSettings)
                .HasForeignKey(d => d.UpdatedBy)
                .HasConstraintName("app_settings_updated_by_fkey");
        });

        modelBuilder.Entity<AuditLog>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("audit_log_pkey");

            entity.ToTable("audit_log");

            entity.HasIndex(e => new { e.Entity, e.EntityId, e.CreatedAt }, "ix_audit_entity").IsDescending(false, false, true);

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Action).HasColumnName("action");
            entity.Property(e => e.ActorId).HasColumnName("actor_id");
            entity.Property(e => e.After)
                .HasColumnType("jsonb")
                .HasColumnName("after");
            entity.Property(e => e.Before)
                .HasColumnType("jsonb")
                .HasColumnName("before");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.Entity).HasColumnName("entity");
            entity.Property(e => e.EntityId).HasColumnName("entity_id");
            entity.Property(e => e.Ip).HasColumnName("ip");

            entity.HasOne(d => d.Actor).WithMany(p => p.AuditLogs)
                .HasForeignKey(d => d.ActorId)
                .HasConstraintName("audit_log_actor_id_fkey");
        });

        modelBuilder.Entity<BankilyAttempt>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("bankily_attempts_pkey");

            entity.ToTable("bankily_attempts");

            entity.HasIndex(e => e.OperationId, "bankily_attempts_operation_id_key").IsUnique();

            entity.HasIndex(e => e.CreatedAt, "ix_bankily_unknown").HasFilter("(status = 'unknown'::text)");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Amount).HasColumnName("amount");
            entity.Property(e => e.Checks).HasColumnName("checks");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.ErrorCode).HasColumnName("error_code");
            entity.Property(e => e.OperationId).HasColumnName("operation_id");
            entity.Property(e => e.PayerPhone).HasColumnName("payer_phone");
            entity.Property(e => e.PaymentId).HasColumnName("payment_id");
            entity.Property(e => e.ResolvedAt).HasColumnName("resolved_at");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'unknown'::text")
                .HasColumnName("status");
            entity.Property(e => e.TransactionId).HasColumnName("transaction_id");

            entity.HasOne(d => d.Payment).WithMany(p => p.BankilyAttempts)
                .HasForeignKey(d => d.PaymentId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("bankily_attempts_payment_id_fkey");
        });

        modelBuilder.Entity<CashHandover>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("cash_handovers_pkey");

            entity.ToTable("cash_handovers");

            entity.HasIndex(e => e.DriverId, "ux_handover_open")
                .IsUnique()
                .HasFilter("(status = 'declared'::text)");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.ConfirmedAt).HasColumnName("confirmed_at");
            entity.Property(e => e.ConfirmedBy).HasColumnName("confirmed_by");
            entity.Property(e => e.Counted).HasColumnName("counted");
            entity.Property(e => e.Declared).HasColumnName("declared");
            entity.Property(e => e.DeclaredAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("declared_at");
            entity.Property(e => e.DriverId).HasColumnName("driver_id");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'declared'::text")
                .HasColumnName("status");

            entity.HasOne(d => d.ConfirmedByNavigation).WithMany(p => p.CashHandovers)
                .HasForeignKey(d => d.ConfirmedBy)
                .HasConstraintName("cash_handovers_confirmed_by_fkey");

            entity.HasOne(d => d.Driver).WithOne(p => p.CashHandover)
                .HasForeignKey<CashHandover>(d => d.DriverId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("cash_handovers_driver_id_fkey");
        });

        modelBuilder.Entity<Credential>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("credentials_pkey");

            entity.ToTable("credentials");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.FailedAttempts).HasColumnName("failed_attempts");
            entity.Property(e => e.LockedUntil).HasColumnName("locked_until");
            entity.Property(e => e.MustChange)
                .HasDefaultValue(true)
                .HasColumnName("must_change");
            entity.Property(e => e.SecretHash).HasColumnName("secret_hash");
            entity.Property(e => e.TotpConfirmedAt).HasColumnName("totp_confirmed_at");
            entity.Property(e => e.TotpSecret).HasColumnName("totp_secret");
            entity.Property(e => e.UpdatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("updated_at");

            entity.HasOne(d => d.User).WithOne(p => p.Credential)
                .HasForeignKey<Credential>(d => d.UserId)
                .HasConstraintName("credentials_user_id_fkey");
        });

        modelBuilder.Entity<CustomerProfile>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("customer_profiles_pkey");

            entity.ToTable("customer_profiles");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.PushOffers).HasColumnName("push_offers");
            entity.Property(e => e.PushOrders)
                .HasDefaultValue(true)
                .HasColumnName("push_orders");
            entity.Property(e => e.TermsAcceptedAt).HasColumnName("terms_accepted_at");
            entity.Property(e => e.TermsVersion).HasColumnName("terms_version");
            entity.Property(e => e.ZoneId).HasColumnName("zone_id");

            entity.HasOne(d => d.User).WithOne(p => p.CustomerProfile)
                .HasForeignKey<CustomerProfile>(d => d.UserId)
                .HasConstraintName("customer_profiles_user_id_fkey");

            entity.HasOne(d => d.Zone).WithMany(p => p.CustomerProfiles)
                .HasForeignKey(d => d.ZoneId)
                .HasConstraintName("customer_profiles_zone_id_fkey");
        });

        modelBuilder.Entity<Device>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("devices_pkey");

            entity.ToTable("devices");

            entity.HasIndex(e => e.PushToken, "devices_push_token_key").IsUnique();

            entity.HasIndex(e => e.UserId, "ix_devices_user");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.App).HasColumnName("app");
            entity.Property(e => e.AppVersion).HasColumnName("app_version");
            entity.Property(e => e.LastSeenAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("last_seen_at");
            entity.Property(e => e.Locale)
                .HasDefaultValueSql("'ar'::text")
                .HasColumnName("locale");
            entity.Property(e => e.Platform).HasColumnName("platform");
            entity.Property(e => e.PushToken).HasColumnName("push_token");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.User).WithMany(p => p.Devices)
                .HasForeignKey(d => d.UserId)
                .HasConstraintName("devices_user_id_fkey");
        });

        modelBuilder.Entity<Driver>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("drivers_pkey");

            entity.ToTable("drivers");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.CashLimit)
                .HasDefaultValue(10000)
                .HasSentinel(-1) // zero is a real limit
                .HasColumnName("cash_limit");
            entity.Property(e => e.DutySince).HasColumnName("duty_since");
            entity.Property(e => e.OnDuty).HasColumnName("on_duty");
            entity.Property(e => e.Plate).HasColumnName("plate");
            entity.Property(e => e.Vehicle).HasColumnName("vehicle");

            entity.HasOne(d => d.User).WithOne(p => p.Driver)
                .HasForeignKey<Driver>(d => d.UserId)
                .HasConstraintName("drivers_user_id_fkey");

            entity.HasMany(d => d.Zones).WithMany(p => p.Drivers)
                .UsingEntity<Dictionary<string, object>>(
                    "DriverZone",
                    r => r.HasOne<Zone>().WithMany()
                        .HasForeignKey("ZoneId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("driver_zones_zone_id_fkey"),
                    l => l.HasOne<Driver>().WithMany()
                        .HasForeignKey("DriverId")
                        .HasConstraintName("driver_zones_driver_id_fkey"),
                    j =>
                    {
                        j.HasKey("DriverId", "ZoneId").HasName("driver_zones_pkey");
                        j.ToTable("driver_zones");
                        j.IndexerProperty<Guid>("DriverId").HasColumnName("driver_id");
                        j.IndexerProperty<Guid>("ZoneId").HasColumnName("zone_id");
                    });
        });

        modelBuilder.Entity<DriverPosition>(entity =>
        {
            entity.HasKey(e => new { e.DriverId, e.RecordedAt }).HasName("driver_positions_pkey");

            entity.ToTable("driver_positions");

            entity.Property(e => e.DriverId).HasColumnName("driver_id");
            entity.Property(e => e.RecordedAt).HasColumnName("recorded_at");
            entity.Property(e => e.AccuracyM).HasColumnName("accuracy_m");
            entity.Property(e => e.Heading).HasColumnName("heading");
            entity.Property(e => e.Location)
                .HasColumnType("geography(Point,4326)")
                .HasColumnName("location");
            entity.Property(e => e.SpeedMps).HasColumnName("speed_mps");

            entity.HasOne(d => d.Driver).WithMany(p => p.DriverPositions)
                .HasForeignKey(d => d.DriverId)
                .HasConstraintName("driver_positions_driver_id_fkey");
        });

        modelBuilder.Entity<StoredFile>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("files_pkey");

            entity.ToTable("files");

            entity.HasIndex(e => e.ObjectKey, "files_object_key_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.ContentType).HasColumnName("content_type");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.ObjectKey).HasColumnName("object_key");
            entity.Property(e => e.Purpose).HasColumnName("purpose");
            entity.Property(e => e.SizeBytes).HasColumnName("size_bytes");
            entity.Property(e => e.UploadedAt).HasColumnName("uploaded_at");
            entity.Property(e => e.UploadedBy).HasColumnName("uploaded_by");

            entity.HasOne(d => d.UploadedByNavigation).WithMany(p => p.Files)
                .HasForeignKey(d => d.UploadedBy)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("files_uploaded_by_fkey");
        });

        modelBuilder.Entity<GarmentCategory>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("garment_categories_pkey");

            entity.ToTable("garment_categories");

            entity.HasIndex(e => e.Code, "garment_categories_code_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.Icon).HasColumnName("icon");
            entity.Property(e => e.IsActive)
                .HasDefaultValue(true)
                .HasColumnName("is_active");
            entity.Property(e => e.NameAr).HasColumnName("name_ar");
            entity.Property(e => e.NameFr).HasColumnName("name_fr");
            entity.Property(e => e.Sort).HasColumnName("sort");
        });

        modelBuilder.Entity<IdempotencyKey>(entity =>
        {
            entity.HasKey(e => new { e.UserId, e.Key }).HasName("idempotency_keys_pkey");

            entity.ToTable("idempotency_keys");

            entity.HasIndex(e => e.CreatedAt, "ix_idempotency_created");

            entity.Property(e => e.UserId).HasColumnName("user_id");
            entity.Property(e => e.Key).HasColumnName("key");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.RequestHash).HasColumnName("request_hash");
            entity.Property(e => e.ResponseBody)
                .HasColumnType("jsonb")
                .HasColumnName("response_body");
            entity.Property(e => e.ResponseCode).HasColumnName("response_code");
        });

        modelBuilder.Entity<Issue>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("issues_pkey");

            entity.ToTable("issues");

            entity.HasIndex(e => e.Number, "issues_number_key").IsUnique();

            entity.HasIndex(e => e.CreatedAt, "ix_issues_open").HasFilter("(status = ANY (ARRAY['open'::text, 'in_progress'::text]))");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.AssignedTo).HasColumnName("assigned_to");
            entity.Property(e => e.BlocksOrder).HasColumnName("blocks_order");
            entity.Property(e => e.ClosedAt).HasColumnName("closed_at");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.Description).HasColumnName("description");
            entity.Property(e => e.Number)
                .ValueGeneratedOnAdd()
                .UseIdentityAlwaysColumn()
                .HasIdentityOptions(101L, null, null, null, null, null)
                .HasColumnName("number");
            entity.Property(e => e.OpenedBy).HasColumnName("opened_by");
            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.Pieces).HasColumnName("pieces");
            entity.Property(e => e.RefundAmount).HasColumnName("refund_amount");
            entity.Property(e => e.Resolution).HasColumnName("resolution");
            entity.Property(e => e.Source).HasColumnName("source");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'open'::text")
                .HasColumnName("status");
            entity.Property(e => e.Type).HasColumnName("type");

            entity.HasOne(d => d.AssignedToNavigation).WithMany(p => p.IssueAssignedToNavigations)
                .HasForeignKey(d => d.AssignedTo)
                .HasConstraintName("issues_assigned_to_fkey");

            entity.HasOne(d => d.OpenedByNavigation).WithMany(p => p.IssueOpenedByNavigations)
                .HasForeignKey(d => d.OpenedBy)
                .HasConstraintName("issues_opened_by_fkey");

            entity.HasOne(d => d.Order).WithMany(p => p.Issues)
                .HasForeignKey(d => d.OrderId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("issues_order_id_fkey");

            entity.HasMany(d => d.Files).WithMany(p => p.Issues)
                .UsingEntity<Dictionary<string, object>>(
                    "IssueFile",
                    r => r.HasOne<StoredFile>().WithMany()
                        .HasForeignKey("FileId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("issue_files_file_id_fkey"),
                    l => l.HasOne<Issue>().WithMany()
                        .HasForeignKey("IssueId")
                        .HasConstraintName("issue_files_issue_id_fkey"),
                    j =>
                    {
                        j.HasKey("IssueId", "FileId").HasName("issue_files_pkey");
                        j.ToTable("issue_files");
                        j.IndexerProperty<Guid>("IssueId").HasColumnName("issue_id");
                        j.IndexerProperty<Guid>("FileId").HasColumnName("file_id");
                    });
        });

        modelBuilder.Entity<Laundry>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("laundries_pkey");

            entity.ToTable("laundries");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.AcceptingJobs)
                .HasDefaultValue(true)
                .HasColumnName("accepting_jobs");
            entity.Property(e => e.AddressLine).HasColumnName("address_line");
            entity.Property(e => e.ContractSignedOn).HasColumnName("contract_signed_on");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.DailyCapacityPieces).HasColumnName("daily_capacity_pieces");
            entity.Property(e => e.Location)
                .HasColumnType("geography(Point,4326)")
                .HasColumnName("location");
            entity.Property(e => e.NameAr).HasColumnName("name_ar");
            entity.Property(e => e.NameFr).HasColumnName("name_fr");
            entity.Property(e => e.PayoutPhone).HasColumnName("payout_phone");
            entity.Property(e => e.Phone).HasColumnName("phone");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'active'::text")
                .HasColumnName("status");
        });

        modelBuilder.Entity<LaundryPrice>(entity =>
        {
            entity.HasKey(e => new { e.PriceVersionId, e.LaundryId, e.CategoryId }).HasName("laundry_prices_pkey");

            entity.ToTable("laundry_prices");

            entity.Property(e => e.PriceVersionId).HasColumnName("price_version_id");
            entity.Property(e => e.LaundryId).HasColumnName("laundry_id");
            entity.Property(e => e.CategoryId).HasColumnName("category_id");
            entity.Property(e => e.LaundryPrice1).HasColumnName("laundry_price");

            entity.HasOne(d => d.Category).WithMany(p => p.LaundryPrices)
                .HasForeignKey(d => d.CategoryId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("laundry_prices_category_id_fkey");

            entity.HasOne(d => d.Laundry).WithMany(p => p.LaundryPrices)
                .HasForeignKey(d => d.LaundryId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("laundry_prices_laundry_id_fkey");

            entity.HasOne(d => d.PriceVersion).WithMany(p => p.LaundryPrices)
                .HasForeignKey(d => d.PriceVersionId)
                .HasConstraintName("laundry_prices_price_version_id_fkey");
        });

        modelBuilder.Entity<LaundryUser>(entity =>
        {
            entity.HasKey(e => e.UserId).HasName("laundry_users_pkey");

            entity.ToTable("laundry_users");

            entity.Property(e => e.UserId)
                .ValueGeneratedNever()
                .HasColumnName("user_id");
            entity.Property(e => e.LaundryId).HasColumnName("laundry_id");

            entity.HasOne(d => d.Laundry).WithMany(p => p.LaundryUsers)
                .HasForeignKey(d => d.LaundryId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("laundry_users_laundry_id_fkey");

            entity.HasOne(d => d.User).WithOne(p => p.LaundryUser)
                .HasForeignKey<LaundryUser>(d => d.UserId)
                .HasConstraintName("laundry_users_user_id_fkey");
        });

        modelBuilder.Entity<LedgerAccount>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("ledger_accounts_pkey");

            entity.ToTable("ledger_accounts");

            entity.HasIndex(e => e.Code, "ledger_accounts_code_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.Kind).HasColumnName("kind");
            entity.Property(e => e.OwnerId).HasColumnName("owner_id");
        });

        modelBuilder.Entity<LedgerEntry>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("ledger_entries_pkey");

            entity.ToTable("ledger_entries");

            entity.HasIndex(e => new { e.Type, e.SourceId }, "posted_once").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.Memo).HasColumnName("memo");
            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.SourceId).HasColumnName("source_id");
            entity.Property(e => e.Type).HasColumnName("type");

            entity.HasOne(d => d.CreatedByNavigation).WithMany(p => p.LedgerEntries)
                .HasForeignKey(d => d.CreatedBy)
                .HasConstraintName("ledger_entries_created_by_fkey");

            entity.HasOne(d => d.Order).WithMany(p => p.LedgerEntries)
                .HasForeignKey(d => d.OrderId)
                .HasConstraintName("ledger_entries_order_id_fkey");
        });

        modelBuilder.Entity<LedgerLine>(entity =>
        {
            entity.HasKey(e => new { e.EntryId, e.AccountId }).HasName("ledger_lines_pkey");

            entity.ToTable("ledger_lines");

            entity.HasIndex(e => e.AccountId, "ix_ledger_lines_account");

            entity.Property(e => e.EntryId).HasColumnName("entry_id");
            entity.Property(e => e.AccountId).HasColumnName("account_id");
            entity.Property(e => e.Amount).HasColumnName("amount");

            entity.HasOne(d => d.Account).WithMany(p => p.LedgerLines)
                .HasForeignKey(d => d.AccountId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("ledger_lines_account_id_fkey");

            entity.HasOne(d => d.Entry).WithMany(p => p.LedgerLines)
                .HasForeignKey(d => d.EntryId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("ledger_lines_entry_id_fkey");
        });

        modelBuilder.Entity<Notification>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("notifications_pkey");

            entity.ToTable("notifications");

            entity.HasIndex(e => new { e.UserId, e.CreatedAt }, "ix_notifications_user").IsDescending(false, true);

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.Params)
                .HasDefaultValueSql("'{}'::jsonb")
                .HasColumnType("jsonb")
                .HasColumnName("params");
            entity.Property(e => e.ReadAt).HasColumnName("read_at");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.Order).WithMany(p => p.Notifications)
                .HasForeignKey(d => d.OrderId)
                .HasConstraintName("notifications_order_id_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.Notifications)
                .HasForeignKey(d => d.UserId)
                .HasConstraintName("notifications_user_id_fkey");
        });

        modelBuilder.Entity<Order>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("orders_pkey");

            entity.ToTable("orders");

            entity.HasIndex(e => e.Code, "ix_orders_code_trgm")
                .HasMethod("gin")
                .HasOperators(new[] { "gin_trgm_ops" });

            entity.HasIndex(e => new { e.CustomerId, e.PlacedAt }, "ix_orders_customer").IsDescending(false, true);

            entity.HasIndex(e => new { e.LaundryId, e.LaundryDueAt }, "ix_orders_laundry").HasFilter("(status = ANY (ARRAY['dispatched'::text, 'pickup_en_route'::text, 'picked_up'::text, 'at_laundry'::text, 'washing'::text]))");

            entity.HasIndex(e => e.ContactName, "ix_orders_name_trgm")
                .HasMethod("gin")
                .HasOperators(new[] { "gin_trgm_ops" });

            entity.HasIndex(e => new { e.Status, e.ReturnDueAt }, "ix_orders_open").HasFilter("(status <> ALL (ARRAY['delivered'::text, 'cancelled'::text]))");

            entity.HasIndex(e => new { e.PlacedAt, e.Id }, "ix_orders_placed").IsDescending();

            entity.HasIndex(e => e.Number, "orders_number_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.AddressLabel).HasColumnName("address_label");
            entity.Property(e => e.AddressLine).HasColumnName("address_line");
            entity.Property(e => e.Adjustment).HasColumnName("adjustment");
            entity.Property(e => e.AtLaundryAt).HasColumnName("at_laundry_at");
            entity.Property(e => e.CancelReason).HasColumnName("cancel_reason");
            entity.Property(e => e.CancelledAt).HasColumnName("cancelled_at");
            entity.Property(e => e.CancelledBy).HasColumnName("cancelled_by");
            entity.Property(e => e.Code)
                .HasComputedColumnSql("('TY-'::text || (number)::text)", true)
                .HasColumnName("code");
            entity.Property(e => e.ConfirmedAt).HasColumnName("confirmed_at");
            entity.Property(e => e.ContactName).HasColumnName("contact_name");
            entity.Property(e => e.ContactPhone).HasColumnName("contact_phone");
            entity.Property(e => e.CountedAt).HasColumnName("counted_at");
            entity.Property(e => e.CustomerId).HasColumnName("customer_id");
            entity.Property(e => e.CustomerNote).HasColumnName("customer_note");
            entity.Property(e => e.DeclaredBags).HasColumnName("declared_bags");
            entity.Property(e => e.DeliveredAt).HasColumnName("delivered_at");
            entity.Property(e => e.DeliveryFee).HasColumnName("delivery_fee");
            entity.Property(e => e.Discount).HasColumnName("discount");
            entity.Property(e => e.DispatchedAt).HasColumnName("dispatched_at");
            entity.Property(e => e.DriverNote).HasColumnName("driver_note");
            entity.Property(e => e.EstimatedTotal).HasColumnName("estimated_total");
            entity.Property(e => e.ItemsTotal).HasColumnName("items_total");
            entity.Property(e => e.LaundryCode)
                .HasMaxLength(4)
                .IsFixedLength()
                .HasColumnName("laundry_code");
            entity.Property(e => e.LaundryCost).HasColumnName("laundry_cost");
            entity.Property(e => e.LaundryDueAt).HasColumnName("laundry_due_at");
            entity.Property(e => e.LaundryId).HasColumnName("laundry_id");
            entity.Property(e => e.LightStarch).HasColumnName("light_starch");
            entity.Property(e => e.Location)
                .HasColumnType("geography(Point,4326)")
                .HasColumnName("location");
            entity.Property(e => e.Number)
                .HasDefaultValueSql("nextval('order_number_seq'::regclass)")
                .HasColumnName("number");
            entity.Property(e => e.OnHold).HasColumnName("on_hold");
            entity.Property(e => e.OutAt).HasColumnName("out_at");
            entity.Property(e => e.PaymentMethod)
                .HasDefaultValueSql("'cash'::text")
                .HasColumnName("payment_method");
            entity.Property(e => e.PaymentStatus)
                .HasDefaultValueSql("'unpaid'::text")
                .HasColumnName("payment_status");
            entity.Property(e => e.PickedUpAt).HasColumnName("picked_up_at");
            entity.Property(e => e.PickupCode)
                .HasMaxLength(4)
                .IsFixedLength()
                .HasColumnName("pickup_code");
            entity.Property(e => e.PickupFrom).HasColumnName("pickup_from");
            entity.Property(e => e.PickupTo).HasColumnName("pickup_to");
            entity.Property(e => e.PlacedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("placed_at");
            entity.Property(e => e.PriceVersionId).HasColumnName("price_version_id");
            entity.Property(e => e.ReadyAt).HasColumnName("ready_at");
            entity.Property(e => e.ReturnDueAt).HasColumnName("return_due_at");
            entity.Property(e => e.SeparateWhites).HasColumnName("separate_whites");
            entity.Property(e => e.SlotId).HasColumnName("slot_id");
            entity.Property(e => e.Source)
                .HasDefaultValueSql("'app'::text")
                .HasColumnName("source");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'placed'::text")
                .HasColumnName("status");
            entity.Property(e => e.Total)
                .HasComputedColumnSql("(((items_total + delivery_fee) - discount) + adjustment)", true)
                .HasColumnName("total");
            entity.Property(e => e.ZoneId).HasColumnName("zone_id");

            entity.HasOne(d => d.CancelledByNavigation).WithMany(p => p.OrderCancelledByNavigations)
                .HasForeignKey(d => d.CancelledBy)
                .HasConstraintName("orders_cancelled_by_fkey");

            entity.HasOne(d => d.Customer).WithMany(p => p.OrderCustomers)
                .HasForeignKey(d => d.CustomerId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("orders_customer_id_fkey");

            entity.HasOne(d => d.Laundry).WithMany(p => p.Orders)
                .HasForeignKey(d => d.LaundryId)
                .HasConstraintName("orders_laundry_id_fkey");

            entity.HasOne(d => d.PriceVersion).WithMany(p => p.Orders)
                .HasForeignKey(d => d.PriceVersionId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("orders_price_version_id_fkey");

            entity.HasOne(d => d.Slot).WithMany(p => p.Orders)
                .HasForeignKey(d => d.SlotId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("orders_slot_id_fkey");

            entity.HasOne(d => d.Zone).WithMany(p => p.Orders)
                .HasForeignKey(d => d.ZoneId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("orders_zone_id_fkey");
        });

        modelBuilder.Entity<OrderBag>(entity =>
        {
            entity.HasKey(e => new { e.OrderId, e.Letter }).HasName("order_bags_pkey");

            entity.ToTable("order_bags");

            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.Letter)
                .HasMaxLength(1)
                .HasColumnName("letter");
            entity.Property(e => e.HeldBy)
                .HasDefaultValueSql("'driver'::text")
                .HasColumnName("held_by");
            entity.Property(e => e.SealedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("sealed_at");
            entity.Property(e => e.SealedBy).HasColumnName("sealed_by");

            entity.HasOne(d => d.Order).WithMany(p => p.OrderBags)
                .HasForeignKey(d => d.OrderId)
                .HasConstraintName("order_bags_order_id_fkey");

            entity.HasOne(d => d.SealedByNavigation).WithMany(p => p.OrderBags)
                .HasForeignKey(d => d.SealedBy)
                .HasConstraintName("order_bags_sealed_by_fkey");
        });

        modelBuilder.Entity<OrderEvent>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("order_events_pkey");

            entity.ToTable("order_events");

            entity.HasIndex(e => new { e.OrderId, e.CreatedAt }, "ix_order_events");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.ActorId).HasColumnName("actor_id");
            entity.Property(e => e.ActorKind).HasColumnName("actor_kind");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.Data)
                .HasDefaultValueSql("'{}'::jsonb")
                .HasColumnType("jsonb")
                .HasColumnName("data");
            entity.Property(e => e.FromStatus).HasColumnName("from_status");
            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.ToStatus).HasColumnName("to_status");
            entity.Property(e => e.Type).HasColumnName("type");

            entity.HasOne(d => d.Actor).WithMany(p => p.OrderEvents)
                .HasForeignKey(d => d.ActorId)
                .HasConstraintName("order_events_actor_id_fkey");

            entity.HasOne(d => d.Order).WithMany(p => p.OrderEvents)
                .HasForeignKey(d => d.OrderId)
                .HasConstraintName("order_events_order_id_fkey");
        });

        modelBuilder.Entity<OrderItem>(entity =>
        {
            entity.HasKey(e => new { e.OrderId, e.Kind, e.CategoryId }).HasName("order_items_pkey");

            entity.ToTable("order_items");

            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.Kind).HasColumnName("kind");
            entity.Property(e => e.CategoryId).HasColumnName("category_id");
            entity.Property(e => e.CustomerUnitPrice).HasColumnName("customer_unit_price");
            entity.Property(e => e.LaundryUnitPrice).HasColumnName("laundry_unit_price");
            entity.Property(e => e.Quantity).HasColumnName("quantity");

            entity.HasOne(d => d.Category).WithMany(p => p.OrderItems)
                .HasForeignKey(d => d.CategoryId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("order_items_category_id_fkey");

            entity.HasOne(d => d.Order).WithMany(p => p.OrderItems)
                .HasForeignKey(d => d.OrderId)
                .HasConstraintName("order_items_order_id_fkey");
        });

        modelBuilder.Entity<OtpChallenge>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("otp_challenges_pkey");

            entity.ToTable("otp_challenges");

            entity.HasIndex(e => new { e.Phone, e.CreatedAt }, "ix_otp_phone").IsDescending(false, true);

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Attempts).HasColumnName("attempts");
            entity.Property(e => e.Channel).HasColumnName("channel");
            entity.Property(e => e.CodeLength).HasColumnName("code_length");
            entity.Property(e => e.ConsumedAt).HasColumnName("consumed_at");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.ExpiresAt).HasColumnName("expires_at");
            entity.Property(e => e.Ip).HasColumnName("ip");
            entity.Property(e => e.MaxAttempts)
                .HasDefaultValue(5)
                .HasColumnName("max_attempts");
            entity.Property(e => e.Phone).HasColumnName("phone");
            entity.Property(e => e.ProviderMessageId).HasColumnName("provider_message_id");
            entity.Property(e => e.Purpose).HasColumnName("purpose");
            entity.Property(e => e.ResendAfter).HasColumnName("resend_after");
        });

        modelBuilder.Entity<Outbox>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("outbox_pkey");

            entity.ToTable("outbox");

            entity.HasIndex(e => e.RunAfter, "ix_outbox_due").HasFilter("(done_at IS NULL)");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Attempts).HasColumnName("attempts");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.DoneAt).HasColumnName("done_at");
            entity.Property(e => e.LastError).HasColumnName("last_error");
            entity.Property(e => e.Payload)
                .HasColumnType("jsonb")
                .HasColumnName("payload");
            entity.Property(e => e.RunAfter)
                .HasDefaultValueSql("now()")
                .HasColumnName("run_after");
            entity.Property(e => e.Type).HasColumnName("type");
        });

        modelBuilder.Entity<Payment>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("payments_pkey");

            entity.ToTable("payments");

            entity.HasIndex(e => e.OrderId, "ix_payments_order");

            entity.HasIndex(e => new { e.Method, e.ProviderReference }, "ux_payments_reference")
                .IsUnique()
                .HasFilter("(provider_reference IS NOT NULL)");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Amount).HasColumnName("amount");
            entity.Property(e => e.Channel).HasColumnName("channel");
            entity.Property(e => e.CollectedBy).HasColumnName("collected_by");
            entity.Property(e => e.ConfirmedAt).HasColumnName("confirmed_at");
            entity.Property(e => e.ConfirmedBy).HasColumnName("confirmed_by");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.Method).HasColumnName("method");
            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.ProviderReference).HasColumnName("provider_reference");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'pending'::text")
                .HasColumnName("status");

            entity.HasOne(d => d.CollectedByNavigation).WithMany(p => p.Payments)
                .HasForeignKey(d => d.CollectedBy)
                .HasConstraintName("payments_collected_by_fkey");

            entity.HasOne(d => d.ConfirmedByNavigation).WithMany(p => p.Payments)
                .HasForeignKey(d => d.ConfirmedBy)
                .HasConstraintName("payments_confirmed_by_fkey");

            entity.HasOne(d => d.Order).WithMany(p => p.Payments)
                .HasForeignKey(d => d.OrderId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("payments_order_id_fkey");
        });

        modelBuilder.Entity<Payout>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("payouts_pkey");

            entity.ToTable("payouts");

            entity.HasIndex(e => new { e.LaundryId, e.CutoffAt }, "payouts_laundry_id_cutoff_at_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Amount).HasColumnName("amount");
            entity.Property(e => e.CutoffAt).HasColumnName("cutoff_at");
            entity.Property(e => e.LaundryId).HasColumnName("laundry_id");
            entity.Property(e => e.PaidAt).HasColumnName("paid_at");
            entity.Property(e => e.PaidBy).HasColumnName("paid_by");
            entity.Property(e => e.Reference).HasColumnName("reference");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'prepared'::text")
                .HasColumnName("status");

            entity.HasOne(d => d.Laundry).WithMany(p => p.Payouts)
                .HasForeignKey(d => d.LaundryId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("payouts_laundry_id_fkey");

            entity.HasOne(d => d.PaidByNavigation).WithMany(p => p.Payouts)
                .HasForeignKey(d => d.PaidBy)
                .HasConstraintName("payouts_paid_by_fkey");
        });

        modelBuilder.Entity<PayoutOrder>(entity =>
        {
            entity.HasKey(e => new { e.PayoutId, e.OrderId }).HasName("payout_orders_pkey");

            entity.ToTable("payout_orders");

            entity.HasIndex(e => e.OrderId, "payout_orders_order_id_key").IsUnique();

            entity.Property(e => e.PayoutId).HasColumnName("payout_id");
            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.Amount).HasColumnName("amount");

            entity.HasOne(d => d.Order).WithOne(p => p.PayoutOrder)
                .HasForeignKey<PayoutOrder>(d => d.OrderId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("payout_orders_order_id_fkey");

            entity.HasOne(d => d.Payout).WithMany(p => p.PayoutOrders)
                .HasForeignKey(d => d.PayoutId)
                .HasConstraintName("payout_orders_payout_id_fkey");
        });

        modelBuilder.Entity<Price>(entity =>
        {
            entity.HasKey(e => new { e.PriceVersionId, e.CategoryId }).HasName("prices_pkey");

            entity.ToTable("prices");

            entity.Property(e => e.PriceVersionId).HasColumnName("price_version_id");
            entity.Property(e => e.CategoryId).HasColumnName("category_id");
            entity.Property(e => e.CustomerPrice).HasColumnName("customer_price");
            entity.Property(e => e.LaundryPrice).HasColumnName("laundry_price");

            entity.HasOne(d => d.Category).WithMany(p => p.Prices)
                .HasForeignKey(d => d.CategoryId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("prices_category_id_fkey");

            entity.HasOne(d => d.PriceVersion).WithMany(p => p.Prices)
                .HasForeignKey(d => d.PriceVersionId)
                .HasConstraintName("prices_price_version_id_fkey");
        });

        modelBuilder.Entity<PriceVersion>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("price_versions_pkey");

            entity.ToTable("price_versions");

            entity.HasIndex(e => e.EffectiveFrom, "price_versions_effective_from_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.CreatedBy).HasColumnName("created_by");
            entity.Property(e => e.EffectiveFrom).HasColumnName("effective_from");
            entity.Property(e => e.Note).HasColumnName("note");

            entity.HasOne(d => d.CreatedByNavigation).WithMany(p => p.PriceVersions)
                .HasForeignKey(d => d.CreatedBy)
                .HasConstraintName("price_versions_created_by_fkey");
        });

        modelBuilder.Entity<Rating>(entity =>
        {
            entity.HasKey(e => e.OrderId).HasName("ratings_pkey");

            entity.ToTable("ratings");

            entity.Property(e => e.OrderId)
                .ValueGeneratedNever()
                .HasColumnName("order_id");
            entity.Property(e => e.Comment).HasColumnName("comment");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.Stars).HasColumnName("stars");

            entity.HasOne(d => d.Order).WithOne(p => p.Rating)
                .HasForeignKey<Rating>(d => d.OrderId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("ratings_order_id_fkey");
        });

        modelBuilder.Entity<Session>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("sessions_pkey");

            entity.ToTable("sessions");

            entity.HasIndex(e => e.UserId, "ix_sessions_user").HasFilter("(revoked_at IS NULL)");

            entity.HasIndex(e => e.RefreshTokenHash, "sessions_refresh_token_hash_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.App).HasColumnName("app");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.DeviceName).HasColumnName("device_name");
            entity.Property(e => e.ExpiresAt).HasColumnName("expires_at");
            entity.Property(e => e.Ip).HasColumnName("ip");
            entity.Property(e => e.LastUsedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("last_used_at");
            entity.Property(e => e.RefreshTokenHash).HasColumnName("refresh_token_hash");
            entity.Property(e => e.ReplacedBy).HasColumnName("replaced_by");
            entity.Property(e => e.RevokedAt).HasColumnName("revoked_at");
            entity.Property(e => e.UserId).HasColumnName("user_id");

            entity.HasOne(d => d.ReplacedByNavigation).WithMany(p => p.InverseReplacedByNavigation)
                .HasForeignKey(d => d.ReplacedBy)
                .HasConstraintName("sessions_replaced_by_fkey");

            entity.HasOne(d => d.User).WithMany(p => p.Sessions)
                .HasForeignKey(d => d.UserId)
                .HasConstraintName("sessions_user_id_fkey");
        });

        modelBuilder.Entity<Slot>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("slots_pkey");

            entity.ToTable("slots");

            entity.HasIndex(e => new { e.Day, e.StartsAt }, "slots_day_starts_at_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.BookableUntil).HasColumnName("bookable_until");
            entity.Property(e => e.Capacity).HasColumnName("capacity");
            entity.Property(e => e.ClosedReason).HasColumnName("closed_reason");
            entity.Property(e => e.Day).HasColumnName("day");
            entity.Property(e => e.EndsAt).HasColumnName("ends_at");
            entity.Property(e => e.IsClosed).HasColumnName("is_closed");
            entity.Property(e => e.LaundryDueAt).HasColumnName("laundry_due_at");
            entity.Property(e => e.Reserved).HasColumnName("reserved");
            entity.Property(e => e.ReturnDueAt).HasColumnName("return_due_at");
            entity.Property(e => e.StartsAt).HasColumnName("starts_at");
        });

        modelBuilder.Entity<SlotTemplate>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("slot_templates_pkey");

            entity.ToTable("slot_templates");

            entity.HasIndex(e => new { e.Weekday, e.StartsAt }, "slot_templates_weekday_starts_at_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Capacity).HasColumnName("capacity");
            entity.Property(e => e.CutoffMinutes)
                .HasDefaultValue(60)
                .HasColumnName("cutoff_minutes");
            entity.Property(e => e.EndsAt).HasColumnName("ends_at");
            entity.Property(e => e.IsActive)
                .HasDefaultValue(true)
                .HasColumnName("is_active");
            entity.Property(e => e.LaundryReadyBy)
                .HasDefaultValueSql("'14:00:00'::time without time zone")
                .HasColumnName("laundry_ready_by");
            entity.Property(e => e.ReturnBy)
                .HasDefaultValueSql("'19:00:00'::time without time zone")
                .HasColumnName("return_by");
            entity.Property(e => e.ReturnDays)
                .HasDefaultValue(1)
                .HasColumnName("return_days");
            entity.Property(e => e.StartsAt).HasColumnName("starts_at");
            entity.Property(e => e.Weekday).HasColumnName("weekday");
        });

        modelBuilder.Entity<Stop>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("stops_pkey");

            entity.ToTable("stops");

            entity.HasIndex(e => new { e.DriverId, e.Day, e.Position }, "ix_stops_round");

            entity.HasIndex(e => new { e.OrderId, e.Type }, "ux_stops_live")
                .IsUnique()
                .HasFilter("(status <> ALL (ARRAY['failed'::text, 'cancelled'::text]))");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.ArrivedAt).HasColumnName("arrived_at");
            entity.Property(e => e.Attempt)
                .HasDefaultValue(1)
                .HasColumnName("attempt");
            entity.Property(e => e.Day).HasColumnName("day");
            entity.Property(e => e.DriverId).HasColumnName("driver_id");
            entity.Property(e => e.FailReason).HasColumnName("fail_reason");
            entity.Property(e => e.FinishedAt).HasColumnName("finished_at");
            entity.Property(e => e.Note).HasColumnName("note");
            entity.Property(e => e.OrderId).HasColumnName("order_id");
            entity.Property(e => e.Position).HasColumnName("position");
            entity.Property(e => e.StartedAt).HasColumnName("started_at");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'pending'::text")
                .HasColumnName("status");
            entity.Property(e => e.Type).HasColumnName("type");
            entity.Property(e => e.WindowFrom).HasColumnName("window_from");
            entity.Property(e => e.WindowTo).HasColumnName("window_to");

            entity.HasOne(d => d.Driver).WithMany(p => p.Stops)
                .HasForeignKey(d => d.DriverId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("stops_driver_id_fkey");

            entity.HasOne(d => d.Order).WithMany(p => p.Stops)
                .HasForeignKey(d => d.OrderId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("stops_order_id_fkey");
        });

        modelBuilder.Entity<User>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("users_pkey");

            entity.ToTable("users");

            entity.HasIndex(e => e.FullName, "ix_users_name_trgm")
                .HasMethod("gin")
                .HasOperators(new[] { "gin_trgm_ops" });

            entity.HasIndex(e => e.Email, "ux_users_email")
                .IsUnique()
                .HasFilter("((email IS NOT NULL) AND (status <> 'deleted'::text))");

            entity.HasIndex(e => new { e.Kind, e.Phone }, "ux_users_kind_phone")
                .IsUnique()
                .HasFilter("(status <> 'deleted'::text)");

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("created_at");
            entity.Property(e => e.DeletedAt).HasColumnName("deleted_at");
            entity.Property(e => e.Email)
                .HasColumnType("citext")
                .HasColumnName("email");
            entity.Property(e => e.FullName).HasColumnName("full_name");
            entity.Property(e => e.Kind).HasColumnName("kind");
            entity.Property(e => e.Locale)
                .HasDefaultValueSql("'ar'::text")
                .HasColumnName("locale");
            entity.Property(e => e.Phone).HasColumnName("phone");
            entity.Property(e => e.Status)
                .HasDefaultValueSql("'active'::text")
                .HasColumnName("status");
            entity.Property(e => e.UpdatedAt)
                .HasDefaultValueSql("now()")
                .HasColumnName("updated_at");
        });

        modelBuilder.Entity<Zone>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("zones_pkey");

            entity.ToTable("zones");

            entity.HasIndex(e => e.Area, "ix_zones_area").HasMethod("gist");

            entity.HasIndex(e => e.Code, "zones_code_key").IsUnique();

            entity.Property(e => e.Id)
                .ValueGeneratedNever()
                .HasColumnName("id");
            entity.Property(e => e.Area)
                .HasColumnType("geography(MultiPolygon,4326)")
                .HasColumnName("area");
            entity.Property(e => e.Code).HasColumnName("code");
            entity.Property(e => e.IsOpen).HasColumnName("is_open");
            entity.Property(e => e.NameAr).HasColumnName("name_ar");
            entity.Property(e => e.NameFr).HasColumnName("name_fr");
            entity.Property(e => e.Sort).HasColumnName("sort");
        });
        modelBuilder.HasSequence("order_number_seq").StartsAt(1001L);

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
