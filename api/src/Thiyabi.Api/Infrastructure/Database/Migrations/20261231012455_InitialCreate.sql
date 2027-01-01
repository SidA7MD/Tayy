-- Thiyabi reference schema.
-- PostgreSQL 16 or newer, with PostGIS.
--
-- Use it as the target for the first Entity Framework migration, then let the
-- migrations be the truth. Rules that hold everywhere:
--   * Money is whole ouguiya (MRU) in integer columns. No decimals, no floats.
--   * Times are timestamptz, stored in UTC. Nouakchott is UTC+0 all year.
--   * Ids are UUID version 7, created by the API (Guid.CreateVersion7()).
--   * Prices, names and addresses are copied onto the order when it is placed,
--     so editing a price or an address never changes an old order.

create extension if not exists postgis;
create extension if not exists citext;
create extension if not exists pg_trgm;

-- ---------------------------------------------------------------- people --

create table users (
  id          uuid primary key,
  kind        text not null check (kind in ('customer','driver','laundry','admin')),
  full_name   text not null check (length(full_name) between 1 and 120),
  phone       text check (phone ~ '^\+222[234][0-9]{7}$'),
  email       citext,
  locale      text not null default 'ar' check (locale in ('ar','fr')),
  status      text not null default 'active' check (status in ('active','blocked','deleted')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz,
  constraint phone_unless_admin check (kind = 'admin' or status = 'deleted' or phone is not null),
  constraint email_if_admin     check (kind <> 'admin' or status = 'deleted' or email is not null)
);
-- One phone may be a customer and a driver, but never two customers.
create unique index ux_users_kind_phone on users (kind, phone) where status <> 'deleted';
create unique index ux_users_email on users (email) where email is not null and status <> 'deleted';
create index ix_users_name_trgm on users using gin (full_name gin_trgm_ops);

create table credentials (          -- PIN for drivers and laundries, password for admins
  user_id           uuid primary key references users (id) on delete cascade,
  secret_hash       text not null,
  must_change       boolean not null default true,
  failed_attempts   int not null default 0,
  locked_until      timestamptz,
  totp_secret       bytea,          -- encrypted by the API, admins only
  totp_confirmed_at timestamptz,
  updated_at        timestamptz not null default now()
);

create table otp_challenges (
  id                  uuid primary key,
  phone               text not null,
  purpose             text not null check (purpose in ('login','signup','change_phone')),
  channel             text not null check (channel in ('whatsapp','sms')),
  provider_message_id text,
  code_length         int not null check (code_length between 4 and 8),
  attempts            int not null default 0,
  max_attempts        int not null default 5,
  resend_after        timestamptz not null,
  expires_at          timestamptz not null,
  consumed_at         timestamptz,
  ip                  inet,
  created_at          timestamptz not null default now()
);
create index ix_otp_phone on otp_challenges (phone, created_at desc);

create table sessions (
  id                 uuid primary key,
  user_id            uuid not null references users (id) on delete cascade,
  app                text not null check (app in ('customer','driver','laundry','admin')),
  refresh_token_hash bytea not null unique,
  replaced_by        uuid references sessions (id),
  device_name        text,
  ip                 inet,
  created_at         timestamptz not null default now(),
  last_used_at       timestamptz not null default now(),
  expires_at         timestamptz not null,
  revoked_at         timestamptz
);
create index ix_sessions_user on sessions (user_id) where revoked_at is null;

create table devices (
  id           uuid primary key,
  user_id      uuid not null references users (id) on delete cascade,
  app          text not null check (app in ('customer','driver','laundry')),
  platform     text not null check (platform in ('android','ios')),
  push_token   text not null unique,
  app_version  text not null,
  locale       text not null default 'ar',
  last_seen_at timestamptz not null default now()
);
create index ix_devices_user on devices (user_id);

-- ------------------------------------------------- places, prices, slots --

create table zones (
  id        uuid primary key,
  code      text not null unique,
  name_ar   text not null,
  name_fr   text not null,
  area      geography (multipolygon, 4326),
  is_open   boolean not null default false,
  sort      int not null default 0
);
create index ix_zones_area on zones using gist (area);

create table customer_profiles (
  user_id           uuid primary key references users (id) on delete cascade,
  zone_id           uuid references zones (id),
  terms_version     text not null,
  terms_accepted_at timestamptz not null,
  push_orders       boolean not null default true,
  push_offers       boolean not null default false
);

create table addresses (
  id          uuid primary key,
  customer_id uuid not null references users (id) on delete cascade,
  kind        text not null default 'home' check (kind in ('home','work','other')),
  label       text not null,
  zone_id     uuid not null references zones (id),
  line        text not null,
  driver_note text check (length(driver_note) <= 200),
  location    geography (point, 4326) not null,
  is_default  boolean not null default false,
  created_at  timestamptz not null default now(),
  deleted_at  timestamptz
);
create unique index ux_addresses_default on addresses (customer_id) where is_default and deleted_at is null;

create table garment_categories (
  id        uuid primary key,
  code      text not null unique,
  name_ar   text not null,
  name_fr   text not null,
  icon      text not null,
  sort      int not null default 0,
  is_active boolean not null default true
);

create table laundries (
  id                    uuid primary key,
  name_fr               text not null,
  name_ar               text not null,
  phone                 text not null,
  address_line          text not null,
  location              geography (point, 4326) not null,
  daily_capacity_pieces int not null check (daily_capacity_pieces > 0),
  accepting_jobs        boolean not null default true,
  contract_signed_on    date,
  payout_phone          text,       -- Bankily number that receives the weekly payout
  status                text not null default 'active' check (status in ('active','paused','ended')),
  created_at            timestamptz not null default now()
);

create table laundry_users (
  user_id    uuid primary key references users (id) on delete cascade,
  laundry_id uuid not null references laundries (id)
);

create table price_versions (
  id             uuid primary key,
  effective_from timestamptz not null unique,
  note           text,
  created_by     uuid references users (id),
  created_at     timestamptz not null default now()
);

create table prices (
  price_version_id uuid not null references price_versions (id) on delete cascade,
  category_id      uuid not null references garment_categories (id),
  customer_price   int not null check (customer_price >= 0),
  laundry_price    int not null check (laundry_price >= 0),
  primary key (price_version_id, category_id)
);

create table laundry_prices (       -- only for a laundry whose contract differs from the standard price
  price_version_id uuid not null references price_versions (id) on delete cascade,
  laundry_id       uuid not null references laundries (id),
  category_id      uuid not null references garment_categories (id),
  laundry_price    int not null check (laundry_price >= 0),
  primary key (price_version_id, laundry_id, category_id)
);

create table slot_templates (
  id               uuid primary key,
  weekday          int not null check (weekday between 0 and 6),   -- 0 = Sunday
  starts_at        time not null,
  ends_at          time not null,
  capacity         int not null check (capacity >= 0),
  cutoff_minutes   int not null default 60,
  return_days      int not null default 1,
  return_by        time not null default '19:00',
  laundry_ready_by time not null default '14:00',
  is_active        boolean not null default true,
  unique (weekday, starts_at),
  check (ends_at > starts_at)
);

create table slots (                -- created from the templates 7 days ahead by a nightly job
  id             uuid primary key,
  day            date not null,
  starts_at      timestamptz not null,
  ends_at        timestamptz not null,
  bookable_until timestamptz not null,
  return_due_at  timestamptz not null,
  laundry_due_at timestamptz not null,
  capacity       int not null check (capacity >= 0),
  reserved       int not null default 0,
  is_closed      boolean not null default false,
  closed_reason  text,
  unique (day, starts_at),
  constraint never_overbooked check (reserved between 0 and capacity)
);

-- --------------------------------------------------------------- drivers --

create table drivers (
  user_id       uuid primary key references users (id) on delete cascade,
  vehicle       text not null,
  plate         text,
  on_duty       boolean not null default false,
  duty_since    timestamptz,
  cash_limit    int not null default 10000 check (cash_limit >= 0)
);

create table driver_zones (
  driver_id uuid not null references drivers (user_id) on delete cascade,
  zone_id   uuid not null references zones (id),
  primary key (driver_id, zone_id)
);

create table driver_positions (     -- kept 7 days, then deleted
  driver_id   uuid not null references drivers (user_id) on delete cascade,
  recorded_at timestamptz not null,
  location    geography (point, 4326) not null,
  accuracy_m  real,
  heading     real,
  speed_mps   real,
  primary key (driver_id, recorded_at)
);

-- ---------------------------------------------------------------- orders --

create sequence order_number_seq start 1001;

create table orders (
  id               uuid primary key,
  number           bigint not null unique default nextval('order_number_seq'),
  code             text generated always as ('TY-' || number::text) stored,
  customer_id      uuid not null references users (id),
  source           text not null default 'app' check (source in ('app','phone')),
  status           text not null default 'placed' check (status in
                     ('placed','dispatched','pickup_en_route','picked_up','at_laundry',
                      'washing','ready','out_for_delivery','delivered','cancelled')),
  on_hold          boolean not null default false,

  declared_bags    int not null check (declared_bags between 1 and 20),
  separate_whites  boolean not null default false,
  light_starch     boolean not null default false,
  customer_note    text check (length(customer_note) <= 300),

  slot_id          uuid not null references slots (id),
  pickup_from      timestamptz not null,
  pickup_to        timestamptz not null,
  laundry_due_at   timestamptz not null,
  return_due_at    timestamptz not null,

  contact_name     text not null,
  contact_phone    text not null,
  zone_id          uuid not null references zones (id),
  address_label    text not null,
  address_line     text not null,
  driver_note      text,
  location         geography (point, 4326) not null,

  laundry_id       uuid references laundries (id),
  price_version_id uuid not null references price_versions (id),
  estimated_total  int check (estimated_total >= 0),
  items_total      int check (items_total >= 0),        -- null until the laundry has counted
  delivery_fee     int not null default 0 check (delivery_fee >= 0),
  discount         int not null default 0 check (discount >= 0),
  adjustment       int not null default 0,
  total            int generated always as (items_total + delivery_fee - discount + adjustment) stored,
  laundry_cost     int check (laundry_cost >= 0),

  payment_method   text not null default 'cash' check (payment_method in ('cash','bankily')),
  payment_status   text not null default 'unpaid' check (payment_status in
                     ('unpaid','pending','paid','part_refunded','refunded')),
  pickup_code      char(4) not null check (pickup_code ~ '^[0-9]{4}$'),
  laundry_code     char(4) not null check (laundry_code ~ '^[0-9]{4}$'),

  placed_at        timestamptz not null default now(),
  dispatched_at    timestamptz,
  picked_up_at     timestamptz,
  at_laundry_at    timestamptz,
  counted_at       timestamptz,
  ready_at         timestamptz,
  out_at           timestamptz,
  delivered_at     timestamptz,
  confirmed_at     timestamptz,     -- the customer's own confirmation, or automatic after 24 h
  cancelled_at     timestamptz,
  cancelled_by     uuid references users (id),
  cancel_reason    text,

  constraint laundry_once_dispatched check (status in ('placed','cancelled') or laundry_id is not null),
  constraint counted_before_washing  check (status not in ('washing','ready','out_for_delivery','delivered')
                                            or (items_total is not null and laundry_cost is not null)),
  constraint total_not_negative      check (total is null or total >= 0)
);
create index ix_orders_customer  on orders (customer_id, placed_at desc);
create index ix_orders_placed    on orders (placed_at desc, id desc);
create index ix_orders_open      on orders (status, return_due_at) where status not in ('delivered','cancelled');
create index ix_orders_laundry   on orders (laundry_id, laundry_due_at) where status in ('dispatched','pickup_en_route','picked_up','at_laundry','washing');
create index ix_orders_code_trgm on orders using gin (code gin_trgm_ops);
create index ix_orders_name_trgm on orders using gin (contact_name gin_trgm_ops);

create table order_items (
  order_id            uuid not null references orders (id) on delete cascade,
  kind                text not null check (kind in ('estimate','counted')),
  category_id         uuid not null references garment_categories (id),
  quantity            int not null check (quantity between 1 and 500),
  customer_unit_price int not null check (customer_unit_price >= 0),
  laundry_unit_price  int not null check (laundry_unit_price >= 0),
  primary key (order_id, kind, category_id)
);

create table order_bags (
  order_id  uuid not null references orders (id) on delete cascade,
  letter    char(1) not null check (letter ~ '^[A-T]$'),      -- printed as TY-2481-A
  held_by   text not null default 'driver' check (held_by in ('driver','laundry','office','customer')),
  sealed_at timestamptz not null default now(),
  sealed_by uuid references drivers (user_id),
  primary key (order_id, letter)
);

create table order_events (         -- append only: every change, who made it, from which app
  id          uuid primary key,
  order_id    uuid not null references orders (id) on delete cascade,
  type        text not null,
  from_status text,
  to_status   text,
  actor_id    uuid references users (id),
  actor_kind  text not null check (actor_kind in ('customer','driver','laundry','admin','system')),
  data        jsonb not null default '{}',
  created_at  timestamptz not null default now()
);
create index ix_order_events on order_events (order_id, created_at);

create table stops (                -- a driver's round is the list of stops for one day
  id          uuid primary key,
  order_id    uuid not null references orders (id),
  driver_id   uuid not null references drivers (user_id),
  type        text not null check (type in ('pickup','laundry_dropoff','laundry_collect','delivery')),
  day         date not null,
  position    int not null,
  status      text not null default 'pending' check (status in
                ('pending','en_route','arrived','handed_over','done','failed','cancelled')),
  window_from timestamptz,
  window_to   timestamptz,
  started_at  timestamptz,
  arrived_at  timestamptz,
  finished_at timestamptz,
  fail_reason text,
  note        text,
  attempt     int not null default 1
);
create unique index ux_stops_live on stops (order_id, type) where status not in ('failed','cancelled');
create index ix_stops_round on stops (driver_id, day, position);

-- ----------------------------------------------------------------- money --

create table payments (
  id                 uuid primary key,
  order_id           uuid not null references orders (id),
  method             text not null check (method in ('cash','bankily')),
  channel            text not null check (channel in ('door','in_app')),
  amount             int not null check (amount > 0),
  status             text not null default 'pending' check (status in ('pending','confirmed','failed','refunded')),
  collected_by       uuid references drivers (user_id),
  provider_reference text,
  created_at         timestamptz not null default now(),
  confirmed_at       timestamptz,
  confirmed_by       uuid references users (id)
);
create index ix_payments_order on payments (order_id);
-- One Bankily reference can pay one order only.
create unique index ux_payments_reference on payments (method, provider_reference) where provider_reference is not null;

create table bankily_attempts (     -- one row per call to Bankily; the passcode is never stored
  id             uuid primary key,
  payment_id     uuid not null references payments (id),
  operation_id   text not null unique,
  payer_phone    text not null,
  amount         int not null check (amount > 0),
  status         text not null default 'unknown' check (status in ('unknown','success','failed')),
  error_code     text,
  transaction_id text,
  checks         int not null default 0,
  created_at     timestamptz not null default now(),
  resolved_at    timestamptz
);
create index ix_bankily_unknown on bankily_attempts (created_at) where status = 'unknown';

create table ledger_accounts (
  id       uuid primary key,
  code     text not null unique,    -- cash:office, cash:driver:<id>, bankily, receivable, payable:laundry:<id>, revenue, laundry_cost, claims, cash_shortage
  kind     text not null check (kind in ('asset','liability','income','expense')),
  owner_id uuid
);

create table ledger_entries (
  id         uuid primary key,
  type       text not null check (type in
               ('order_delivered','laundry_earned','payment','cash_handover','payout','refund','correction')),
  source_id  uuid not null,         -- the order, payment, handover, payout or issue behind it
  order_id   uuid references orders (id),
  memo       text,
  created_by uuid references users (id),
  created_at timestamptz not null default now(),
  constraint posted_once unique (type, source_id)
);

create table ledger_lines (
  entry_id   uuid not null references ledger_entries (id),
  account_id uuid not null references ledger_accounts (id),
  amount     int not null check (amount <> 0),      -- plus = debit, minus = credit
  primary key (entry_id, account_id)
);
create index ix_ledger_lines_account on ledger_lines (account_id);

-- Every entry must balance. Checked when the transaction commits.
create function ledger_entry_balances() returns trigger language plpgsql as $$
declare s bigint; n int;
begin
  select coalesce(sum(amount), 0), count(*) into s, n from ledger_lines where entry_id = new.entry_id;
  if s <> 0 or n < 2 then
    raise exception 'ledger entry % does not balance (sum %, lines %)', new.entry_id, s, n;
  end if;
  return null;
end $$;
create constraint trigger tr_ledger_balances after insert on ledger_lines
  deferrable initially deferred for each row execute function ledger_entry_balances();

-- Money history is never edited. A mistake is fixed with a new 'correction' entry.
create function refuse_change() returns trigger language plpgsql as $$
begin raise exception '% is append only', tg_table_name; end $$;
create trigger tr_ledger_entries_ro before update or delete on ledger_entries for each row execute function refuse_change();
create trigger tr_ledger_lines_ro   before update or delete on ledger_lines   for each row execute function refuse_change();
create trigger tr_order_events_ro   before update or delete on order_events   for each row execute function refuse_change();

create table cash_handovers (
  id             uuid primary key,
  driver_id      uuid not null references drivers (user_id),
  declared       int not null check (declared >= 0),
  counted        int check (counted >= 0),
  status         text not null default 'declared' check (status in ('declared','confirmed')),
  declared_at    timestamptz not null default now(),
  confirmed_at   timestamptz,
  confirmed_by   uuid references users (id)
);
create unique index ux_handover_open on cash_handovers (driver_id) where status = 'declared';

create table payouts (
  id           uuid primary key,
  laundry_id   uuid not null references laundries (id),
  cutoff_at    timestamptz not null,
  amount       int not null check (amount > 0),
  status       text not null default 'prepared' check (status in ('prepared','paid')),
  reference    text,
  paid_at      timestamptz,
  paid_by      uuid references users (id),
  unique (laundry_id, cutoff_at)
);
create table payout_orders (
  payout_id uuid not null references payouts (id) on delete cascade,
  order_id  uuid not null unique references orders (id),    -- an order is paid to a laundry once
  amount    int not null,
  primary key (payout_id, order_id)
);

-- ------------------------------------------- problems, files, messages --

create table files (
  id           uuid primary key,
  purpose      text not null check (purpose in ('issue_photo','delivery_photo','driver_photo')),
  object_key   text not null unique,
  content_type text not null check (content_type in ('image/jpeg','image/webp')),
  size_bytes   int not null check (size_bytes between 1 and 5242880),
  uploaded_by  uuid not null references users (id),
  uploaded_at  timestamptz,
  created_at   timestamptz not null default now()
);

create table issues (
  id            uuid primary key,
  number        bigint generated always as identity (start with 101) unique,
  order_id      uuid not null references orders (id),
  opened_by     uuid references users (id),
  source        text not null check (source in ('customer','driver','laundry','admin','system')),
  type          text not null check (type in
                  ('missing_piece','damaged','stain','wrong_bag','late','price','payment',
                   'customer_absent','code_mismatch','behaviour','other')),
  description   text check (length(description) <= 1000),
  pieces        int check (pieces > 0),
  blocks_order  boolean not null default false,
  status        text not null default 'open' check (status in ('open','in_progress','resolved','rejected')),
  resolution    text check (resolution in ('refund','rewash','found','apology','none')),
  refund_amount int check (refund_amount >= 0),
  assigned_to   uuid references users (id),
  created_at    timestamptz not null default now(),
  closed_at     timestamptz
);
create index ix_issues_open on issues (created_at) where status in ('open','in_progress');
create table issue_files (
  issue_id uuid not null references issues (id) on delete cascade,
  file_id  uuid not null references files (id),
  primary key (issue_id, file_id)
);

create table ratings (
  order_id   uuid primary key references orders (id),
  stars      int not null check (stars between 1 and 5),
  comment    text check (length(comment) <= 500),
  created_at timestamptz not null default now()
);

create table notifications (
  id         uuid primary key,
  user_id    uuid not null references users (id) on delete cascade,
  type       text not null,
  order_id   uuid references orders (id),
  params     jsonb not null default '{}',     -- the app writes the sentence in the user's language
  created_at timestamptz not null default now(),
  read_at    timestamptz
);
create index ix_notifications_user on notifications (user_id, created_at desc);

-- -------------------------------------------------------------- plumbing --

create table idempotency_keys (
  user_id       uuid not null,
  key           uuid not null,
  request_hash  bytea not null,
  response_code int,
  response_body jsonb,
  created_at    timestamptz not null default now(),
  primary key (user_id, key)
);
create index ix_idempotency_created on idempotency_keys (created_at);

create table outbox (               -- messages to send after the transaction commits
  id           uuid primary key,
  type         text not null,
  payload      jsonb not null,
  created_at   timestamptz not null default now(),
  run_after    timestamptz not null default now(),
  attempts     int not null default 0,
  done_at      timestamptz,
  last_error   text
);
create index ix_outbox_due on outbox (run_after) where done_at is null;

create table app_settings (
  key        text primary key,
  value      jsonb not null,
  updated_by uuid references users (id),
  updated_at timestamptz not null default now()
);

create table admin_roles (
  user_id uuid primary key references users (id) on delete cascade,
  role    text not null check (role in ('owner','dispatcher','support','finance'))
);

create table audit_log (
  id         uuid primary key,
  actor_id   uuid references users (id),
  action     text not null,
  entity     text not null,
  entity_id  uuid,
  before     jsonb,
  after      jsonb,
  ip         inet,
  created_at timestamptz not null default now()
);
create index ix_audit_entity on audit_log (entity, entity_id, created_at desc);
