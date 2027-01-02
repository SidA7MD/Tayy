-- Orders, people and prices from the designs, for your computer only. Never load this on staging
-- or production. scripts/seed-dev.sh runs it on an empty database after the migrations.
--
-- Dates are relative to today, so the round and the order list always look current.
-- Phone numbers are invented and follow the format the schema checks.

\set ON_ERROR_STOP on
set time zone 'UTC';   -- Nouakchott is UTC+0 all year
begin;

-- A time on a day relative to today, as a UTC timestamp.
create function pg_temp.at(day_offset int, t time) returns timestamptz
  language sql stable as $$ select ((current_date + day_offset) + t) at time zone 'UTC' $$;

-- ---------------------------------------------------------------- places --

insert into zones (id, code, name_ar, name_fr, area, is_open, sort) values
  ('01970000-0000-7000-8000-000000000101', 'teyarett', 'تيارت', 'Teyarett',
   'SRID=4326;MULTIPOLYGON(((-15.975 18.105,-15.935 18.105,-15.935 18.145,-15.975 18.145,-15.975 18.105)))', true, 1),
  ('01970000-0000-7000-8000-000000000102', 'tevragh_zeina', 'تفرغ زينة', 'Tevragh Zeina', null, false, 2),
  ('01970000-0000-7000-8000-000000000103', 'ksar', 'لكصر', 'Ksar', null, false, 3);

-- ---------------------------------------------------------------- prices --

insert into garment_categories (id, code, name_ar, name_fr, icon, sort) values
  ('01970000-0000-7000-8000-000000000201', 'boubou', 'دراعة', 'Boubou', 'boubou', 1),
  ('01970000-0000-7000-8000-000000000202', 'melhfa', 'ملحفة', 'Melhfa', 'melhfa', 2),
  ('01970000-0000-7000-8000-000000000203', 'other', 'ملابس أخرى', 'Autres vêtements', 'shirt', 3);

insert into price_versions (id, effective_from, note) values
  ('01970000-0000-7000-8000-000000000301', '2026-12-01T00:00:00Z', 'Prix de lancement');

-- The customer pays the margin: 2 MRU a piece (docs/01-start-here.md).
insert into prices (price_version_id, category_id, customer_price, laundry_price) values
  ('01970000-0000-7000-8000-000000000301', '01970000-0000-7000-8000-000000000201', 52, 50),
  ('01970000-0000-7000-8000-000000000301', '01970000-0000-7000-8000-000000000202', 22, 20),
  ('01970000-0000-7000-8000-000000000301', '01970000-0000-7000-8000-000000000203', 32, 30);

-- ---------------------------------------------------------------- people --

insert into users (id, kind, full_name, phone, email, locale) values
  ('01970000-0000-7000-8000-000000000001', 'admin',    'Propriétaire Thiyabi',  null,           'owner@thiyabi.mr', 'fr'),
  ('01970000-0000-7000-8000-000000000011', 'driver',   'Sidi Brahim',        '+22236000011', null, 'ar'),
  ('01970000-0000-7000-8000-000000000012', 'driver',   'Moussa Ba',          '+22236000012', null, 'ar'),
  ('01970000-0000-7000-8000-000000000021', 'laundry',  'Accueil En-Nour',    '+22246000021', null, 'ar'),
  ('01970000-0000-7000-8000-000000000022', 'laundry',  'Accueil Al-Baraka',  '+22246000022', null, 'ar'),
  ('01970000-0000-7000-8000-000000000031', 'customer', 'Mariem Ahmed',       '+22222000031', null, 'ar'),
  ('01970000-0000-7000-8000-000000000032', 'customer', 'Cheikh Ould Ahmed',  '+22222000032', null, 'ar'),
  ('01970000-0000-7000-8000-000000000033', 'customer', 'Fatimetou Mint Sidi','+22222000033', null, 'fr'),
  ('01970000-0000-7000-8000-000000000034', 'customer', 'Aminetou Ba',        '+22222000034', null, 'ar');

-- Sign-in secrets come with the sign-in tasks (1.5 to 1.7), which choose how they are hashed.
insert into admin_roles (user_id, role) values ('01970000-0000-7000-8000-000000000001', 'owner');

insert into customer_profiles (user_id, zone_id, terms_version, terms_accepted_at)
select id, '01970000-0000-7000-8000-000000000101', '2026-12', pg_temp.at(-30, '10:00')
from users where kind = 'customer';

insert into addresses (id, customer_id, kind, label, zone_id, line, driver_note, location, is_default) values
  ('01970000-0000-7000-8000-000000000501', '01970000-0000-7000-8000-000000000031', 'home', 'Maison',
   '01970000-0000-7000-8000-000000000101', 'Teyarett, îlot B, rue 42-118', 'Porte verte, après la boutique',
   'SRID=4326;POINT(-15.9558 18.1265)', true),
  ('01970000-0000-7000-8000-000000000502', '01970000-0000-7000-8000-000000000032', 'home', 'Maison',
   '01970000-0000-7000-8000-000000000101', 'Teyarett, près du marché', null,
   'SRID=4326;POINT(-15.9491 18.1302)', true),
  ('01970000-0000-7000-8000-000000000503', '01970000-0000-7000-8000-000000000033', 'work', 'Bureau',
   '01970000-0000-7000-8000-000000000101', 'Teyarett, rue 42-205, deuxième étage', 'Demander à l''accueil',
   'SRID=4326;POINT(-15.9612 18.1221)', true),
  ('01970000-0000-7000-8000-000000000504', '01970000-0000-7000-8000-000000000034', 'home', 'Maison',
   '01970000-0000-7000-8000-000000000101', 'Teyarett, îlot H', null,
   'SRID=4326;POINT(-15.9533 18.1338)', true);

-- ------------------------------------------------------------- laundries --

-- Capacities from the designs: 150, 100 and 120 pieces a day.
insert into laundries (id, name_fr, name_ar, phone, address_line, location, daily_capacity_pieces, contract_signed_on, payout_phone) values
  ('01970000-0000-7000-8000-000000000401', 'En-Nour',   'النور',  '+22245000401', 'Teyarett, avenue principale',
   'SRID=4326;POINT(-15.9520 18.1280)', 150, '2026-12-15', '+22245000401'),
  ('01970000-0000-7000-8000-000000000402', 'Al-Baraka', 'البركة', '+22245000402', 'Teyarett, près de la mosquée',
   'SRID=4326;POINT(-15.9580 18.1310)', 100, '2026-12-18', '+22245000402'),
  ('01970000-0000-7000-8000-000000000403', 'Ech-Chems', 'الشمس',  '+22245000403', 'Teyarett, carrefour nord',
   'SRID=4326;POINT(-15.9470 18.1360)', 120, null, null);

insert into laundry_users (user_id, laundry_id) values
  ('01970000-0000-7000-8000-000000000021', '01970000-0000-7000-8000-000000000401'),
  ('01970000-0000-7000-8000-000000000022', '01970000-0000-7000-8000-000000000402');

-- --------------------------------------------------------------- drivers --

insert into drivers (user_id, vehicle, plate, on_duty, duty_since) values
  ('01970000-0000-7000-8000-000000000011', 'Moto', '1234 AA 00', true, pg_temp.at(0, '11:30')),
  ('01970000-0000-7000-8000-000000000012', 'Moto', '5678 AB 00', true, pg_temp.at(0, '12:00'));

insert into driver_zones (driver_id, zone_id)
select user_id, '01970000-0000-7000-8000-000000000101' from drivers;

-- ------------------------------------------------------- pickup windows --

-- Four windows a day, 20 orders each; booking closes 60 minutes before; back the next day by 19:00.
insert into slot_templates (id, weekday, starts_at, ends_at, capacity)
select gen_random_uuid(), d, s, s + interval '2 hours', 20
from generate_series(0, 6) d, unnest(array['12:00','14:00','16:00','18:00']::time[]) s;

-- A nightly job will create these. Here: from two days ago to three days ahead.
insert into slots (id, day, starts_at, ends_at, bookable_until, return_due_at, laundry_due_at, capacity)
select gen_random_uuid(), current_date + o,
       pg_temp.at(o, t.starts_at), pg_temp.at(o, t.ends_at),
       pg_temp.at(o, t.starts_at) - make_interval(mins => t.cutoff_minutes),
       pg_temp.at(o + t.return_days, t.return_by), pg_temp.at(o + t.return_days, t.laundry_ready_by),
       t.capacity
from generate_series(-2, 3) o
join slot_templates t on t.weekday = extract(dow from current_date + o);

-- ---------------------------------------------------------------- orders --

-- One order in each state. TY-2481 is the example every test uses: 4, 5 and 10 pieces, 638 and 600.
insert into orders (
  id, number, customer_id, source, status, declared_bags, light_starch, separate_whites,
  slot_id, pickup_from, pickup_to, laundry_due_at, return_due_at,
  contact_name, contact_phone, zone_id, address_label, address_line, driver_note, location,
  laundry_id, price_version_id, estimated_total, items_total, laundry_cost,
  payment_method, payment_status, pickup_code, laundry_code,
  placed_at, dispatched_at, picked_up_at, at_laundry_at, counted_at, ready_at, out_at, delivered_at, confirmed_at,
  cancelled_at, cancelled_by, cancel_reason)
select ('01970000-0000-7000-8000-00000000' || v.number)::uuid, v.number, u.id, v.source, v.status, v.bags, v.starch, v.whites,
       s.id, s.starts_at, s.ends_at, s.laundry_due_at, s.return_due_at,
       u.full_name, u.phone, a.zone_id, a.label, a.line, a.driver_note, a.location,
       v.laundry_id, '01970000-0000-7000-8000-000000000301', v.estimated, v.items_total, v.laundry_cost,
       'cash', v.payment_status, v.pickup_code, v.laundry_code,
       v.placed_at, v.dispatched_at, v.picked_up_at, v.at_laundry_at, v.counted_at, v.ready_at, v.out_at, v.delivered_at, v.confirmed_at,
       v.cancelled_at, case when v.cancelled_at is not null then u.id end, v.cancel_reason
from (values
  -- number, customer, source, status, bags, starch, whites, day, window, laundry, estimated, counted, cost, paid, codes, times...
  (2466, '01970000-0000-7000-8000-000000000031'::uuid, 'app', 'delivered', 1, false, false, -2, '18:00'::time,
   '01970000-0000-7000-8000-000000000401'::uuid, 296, 328, 310, 'paid', '5281', '6604',
   pg_temp.at(-3, '20:10'), pg_temp.at(-2, '09:00'), pg_temp.at(-2, '18:40'), pg_temp.at(-2, '19:30'), pg_temp.at(-2, '21:00'),
   pg_temp.at(-1, '13:10'), pg_temp.at(-1, '15:30'), pg_temp.at(-1, '16:05'), pg_temp.at(-1, '16:20'), null::timestamptz, null),
  (2463, '01970000-0000-7000-8000-000000000033', 'app', 'out_for_delivery', 1, false, false, -1, '12:00',
   '01970000-0000-7000-8000-000000000401', 232, 264, 250, 'unpaid', '1937', '2650',
   pg_temp.at(-2, '19:45'), pg_temp.at(-1, '08:30'), pg_temp.at(-1, '12:35'), pg_temp.at(-1, '13:20'), pg_temp.at(-1, '15:10'),
   pg_temp.at(0, '12:40'), pg_temp.at(0, '15:05'), null, null, null, null),
  (2468, '01970000-0000-7000-8000-000000000032', 'phone', 'ready', 1, true, false, -1, '16:00',
   '01970000-0000-7000-8000-000000000402', 336, 324, 300, 'unpaid', '8015', '7302',
   pg_temp.at(-1, '09:15'), pg_temp.at(-1, '10:00'), pg_temp.at(-1, '16:30'), pg_temp.at(-1, '17:15'), pg_temp.at(-1, '18:30'),
   pg_temp.at(0, '13:00'), null, null, null, null, null),
  (2481, '01970000-0000-7000-8000-000000000031', 'app', 'washing', 2, false, true, -1, '14:00',
   '01970000-0000-7000-8000-000000000401', 574, 638, 600, 'unpaid', '4196', '3318',
   pg_temp.at(-2, '21:30'), pg_temp.at(-1, '09:10'), pg_temp.at(-1, '14:50'), pg_temp.at(-1, '15:40'), pg_temp.at(-1, '16:20'),
   null, null, null, null, null, null),
  (2477, '01970000-0000-7000-8000-000000000034', 'app', 'picked_up', 2, false, false, 0, '12:00',
   '01970000-0000-7000-8000-000000000401', 472, null, null, 'unpaid', '7740', '1209',
   pg_temp.at(-1, '20:00'), pg_temp.at(0, '09:00'), pg_temp.at(0, '12:45'), null, null,
   null, null, null, null, null, null),
  (2479, '01970000-0000-7000-8000-000000000033', 'app', 'dispatched', 1, false, false, 0, '14:00',
   '01970000-0000-7000-8000-000000000401', 256, null, null, 'unpaid', '3052', '8841',
   pg_temp.at(-1, '22:15'), pg_temp.at(0, '09:05'), null, null, null,
   null, null, null, null, null, null),
  (2482, '01970000-0000-7000-8000-000000000032', 'app', 'placed', 2, false, false, 0, '16:00',
   null, 412, null, null, 'unpaid', '6127', '4473',
   pg_temp.at(0, '08:20'), null, null, null, null,
   null, null, null, null, null, null),
  (2470, '01970000-0000-7000-8000-000000000034', 'app', 'cancelled', 1, false, false, -1, '18:00',
   null, 160, null, null, 'unpaid', '2290', '5566',
   pg_temp.at(-2, '18:00'), null, null, null, null,
   null, null, null, null, pg_temp.at(-2, '19:10'), 'Je serai absente')
) as v (number, customer_id, source, status, bags, starch, whites, day_offset, window_start,
        laundry_id, estimated, items_total, laundry_cost, payment_status, pickup_code, laundry_code,
        placed_at, dispatched_at, picked_up_at, at_laundry_at, counted_at,
        ready_at, out_at, delivered_at, confirmed_at, cancelled_at, cancel_reason)
join users u on u.id = v.customer_id
join addresses a on a.customer_id = u.id and a.is_default
join slots s on s.starts_at = pg_temp.at(v.day_offset, v.window_start);

do $$ begin perform setval('order_number_seq', (select max(number) from orders)); end $$;

update slots s set reserved = (select count(*) from orders o where o.slot_id = s.id and o.status <> 'cancelled');

-- What the customer declared, then what the laundry counted. Prices are copied from the price list.
insert into order_items (order_id, kind, category_id, quantity, customer_unit_price, laundry_unit_price)
select o.id, v.kind, c.id, v.quantity, p.customer_price, p.laundry_price
from (values
  (2466, 'estimate', 'boubou', 3), (2466, 'estimate', 'melhfa', 2), (2466, 'estimate', 'other', 3),
  (2466, 'counted',  'boubou', 3), (2466, 'counted',  'melhfa', 2), (2466, 'counted',  'other', 4),
  (2463, 'estimate', 'boubou', 2), (2463, 'estimate', 'other', 4),
  (2463, 'counted',  'boubou', 2), (2463, 'counted',  'other', 5),
  (2468, 'estimate', 'melhfa', 8), (2468, 'estimate', 'other', 5),
  (2468, 'counted',  'melhfa', 6), (2468, 'counted',  'other', 6),
  (2481, 'estimate', 'boubou', 4), (2481, 'estimate', 'melhfa', 5), (2481, 'estimate', 'other', 8),
  (2481, 'counted',  'boubou', 4), (2481, 'counted',  'melhfa', 5), (2481, 'counted',  'other', 10),
  (2477, 'estimate', 'boubou', 6), (2477, 'estimate', 'other', 5),
  (2479, 'estimate', 'other', 8),
  (2482, 'estimate', 'boubou', 3), (2482, 'estimate', 'other', 8),
  (2470, 'estimate', 'other', 5)
) as v (number, kind, category, quantity)
join orders o on o.number = v.number
join garment_categories c on c.code = v.category
join prices p on p.category_id = c.id and p.price_version_id = o.price_version_id;

-- Sealed bags, and who holds them now.
insert into order_bags (order_id, letter, held_by, sealed_at, sealed_by)
select o.id, v.letter, v.held_by, o.picked_up_at, '01970000-0000-7000-8000-000000000011'
from (values
  (2466, 'A', 'customer'), (2463, 'A', 'driver'), (2468, 'A', 'laundry'),
  (2481, 'A', 'laundry'), (2481, 'B', 'laundry'), (2477, 'A', 'driver'), (2477, 'B', 'driver')
) as v (number, letter, held_by)
join orders o on o.number = v.number;

-- Every change of state, in order, with who made it.
insert into order_events (id, order_id, type, from_status, to_status, actor_id, actor_kind, created_at)
select gen_random_uuid(), o.id, v.to_status, v.from_status, v.to_status,
       case v.actor_kind
         when 'customer' then o.customer_id
         when 'admin'    then '01970000-0000-7000-8000-000000000001'::uuid
         when 'driver'   then '01970000-0000-7000-8000-000000000011'::uuid
         when 'laundry'  then (select user_id from laundry_users lu where lu.laundry_id = o.laundry_id)
       end,
       v.actor_kind,
       case v.to_status
         when 'placed'           then o.placed_at
         when 'dispatched'       then o.dispatched_at
         when 'pickup_en_route'  then o.picked_up_at - interval '25 minutes'
         when 'picked_up'        then o.picked_up_at
         when 'at_laundry'       then o.at_laundry_at
         when 'washing'          then o.counted_at
         when 'ready'            then o.ready_at
         when 'out_for_delivery' then o.out_at
         when 'delivered'        then o.delivered_at
         when 'cancelled'        then o.cancelled_at
       end
from orders o
join lateral (values
  (1, null,               'placed',           case when o.source = 'phone' then 'admin' else 'customer' end),
  (2, 'placed',           'dispatched',       'admin'),
  (3, 'dispatched',       'pickup_en_route',  'driver'),
  (4, 'pickup_en_route',  'picked_up',        'driver'),
  (5, 'picked_up',        'at_laundry',       'laundry'),
  (6, 'at_laundry',       'washing',          'laundry'),
  (7, 'washing',          'ready',            'laundry'),
  (8, 'ready',            'out_for_delivery', 'driver'),
  (9, 'out_for_delivery', 'delivered',        'driver')
) as v (step, from_status, to_status, actor_kind) on true
where v.step <= case o.status
  when 'placed' then 1 when 'dispatched' then 2 when 'pickup_en_route' then 3 when 'picked_up' then 4
  when 'at_laundry' then 5 when 'washing' then 6 when 'ready' then 7 when 'out_for_delivery' then 8
  when 'delivered' then 9 when 'cancelled' then 1 end;

insert into order_events (id, order_id, type, from_status, to_status, actor_id, actor_kind, data, created_at)
select gen_random_uuid(), o.id, 'cancelled', 'placed', 'cancelled', o.customer_id, 'customer',
       jsonb_build_object('reason', o.cancel_reason), o.cancelled_at
from orders o where o.status = 'cancelled';

-- ----------------------------------------------------------------- round --

-- Today's round for Sidi Brahim and Moussa Ba, plus the finished stops of the last two days.
insert into stops (id, order_id, driver_id, type, day, position, status, window_from, window_to, started_at, arrived_at, finished_at)
select gen_random_uuid(), o.id, v.driver_id, v.type, current_date + v.day_offset, v.position, v.status,
       case when v.type = 'pickup' then o.pickup_from end,
       case when v.type = 'pickup' then o.pickup_to end,
       v.started_at, v.arrived_at, v.finished_at
from (values
  (2466, '01970000-0000-7000-8000-000000000011'::uuid, 'pickup',          -2, 1, 'done', pg_temp.at(-2, '18:10'), pg_temp.at(-2, '18:30'), pg_temp.at(-2, '18:40')),
  (2466, '01970000-0000-7000-8000-000000000011',       'laundry_dropoff', -2, 2, 'done', pg_temp.at(-2, '19:05'), pg_temp.at(-2, '19:25'), pg_temp.at(-2, '19:30')),
  (2466, '01970000-0000-7000-8000-000000000011',       'laundry_collect', -1, 1, 'done', pg_temp.at(-1, '15:00'), pg_temp.at(-1, '15:20'), pg_temp.at(-1, '15:30')),
  (2466, '01970000-0000-7000-8000-000000000011',       'delivery',        -1, 2, 'done', pg_temp.at(-1, '15:35'), pg_temp.at(-1, '16:00'), pg_temp.at(-1, '16:05')),
  (2481, '01970000-0000-7000-8000-000000000011',       'pickup',          -1, 3, 'done', pg_temp.at(-1, '14:20'), pg_temp.at(-1, '14:40'), pg_temp.at(-1, '14:50')),
  (2481, '01970000-0000-7000-8000-000000000011',       'laundry_dropoff', -1, 4, 'done', pg_temp.at(-1, '15:20'), pg_temp.at(-1, '15:35'), pg_temp.at(-1, '15:40')),
  (2477, '01970000-0000-7000-8000-000000000011',       'pickup',           0, 1, 'done', pg_temp.at(0, '12:20'), pg_temp.at(0, '12:38'), pg_temp.at(0, '12:45')),
  (2463, '01970000-0000-7000-8000-000000000011',       'laundry_collect',  0, 2, 'done', pg_temp.at(0, '14:40'), pg_temp.at(0, '15:00'), pg_temp.at(0, '15:05')),
  (2463, '01970000-0000-7000-8000-000000000011',       'delivery',         0, 3, 'en_route', pg_temp.at(0, '15:10'), null, null),
  (2477, '01970000-0000-7000-8000-000000000011',       'laundry_dropoff',  0, 4, 'pending', null, null, null),
  (2479, '01970000-0000-7000-8000-000000000011',       'pickup',           0, 5, 'pending', null, null, null),
  (2468, '01970000-0000-7000-8000-000000000012',       'laundry_collect',  0, 1, 'pending', null, null, null),
  (2468, '01970000-0000-7000-8000-000000000012',       'delivery',         0, 2, 'pending', null, null, null)
) as v (number, driver_id, type, day_offset, position, status, started_at, arrived_at, finished_at)
join orders o on o.number = v.number;

-- ----------------------------------------------------------------- money --

insert into ledger_accounts (id, code, kind, owner_id) values
  ('01970000-0000-7000-8000-000000000601', 'cash:office',   'asset',   null),
  ('01970000-0000-7000-8000-000000000602', 'bankily',       'asset',   null),
  ('01970000-0000-7000-8000-000000000603', 'receivable',    'asset',   null),
  ('01970000-0000-7000-8000-000000000604', 'revenue',       'income',  null),
  ('01970000-0000-7000-8000-000000000605', 'laundry_cost',  'expense', null),
  ('01970000-0000-7000-8000-000000000606', 'claims',        'expense', null),
  ('01970000-0000-7000-8000-000000000607', 'cash_shortage', 'expense', null),
  ('01970000-0000-7000-8000-000000000611', 'cash:driver:01970000-0000-7000-8000-000000000011', 'asset', '01970000-0000-7000-8000-000000000011'),
  ('01970000-0000-7000-8000-000000000612', 'cash:driver:01970000-0000-7000-8000-000000000012', 'asset', '01970000-0000-7000-8000-000000000012'),
  ('01970000-0000-7000-8000-000000000621', 'payable:laundry:01970000-0000-7000-8000-000000000401', 'liability', '01970000-0000-7000-8000-000000000401'),
  ('01970000-0000-7000-8000-000000000622', 'payable:laundry:01970000-0000-7000-8000-000000000402', 'liability', '01970000-0000-7000-8000-000000000402'),
  ('01970000-0000-7000-8000-000000000623', 'payable:laundry:01970000-0000-7000-8000-000000000403', 'liability', '01970000-0000-7000-8000-000000000403');

-- TY-2466 was delivered and paid in cash to Sidi Brahim: 328 for the customer, 310 for En-Nour.
insert into payments (id, order_id, method, channel, amount, status, collected_by, created_at, confirmed_at) values
  ('01970000-0000-7000-8000-000000000701', '01970000-0000-7000-8000-000000002466', 'cash', 'door', 328, 'confirmed',
   '01970000-0000-7000-8000-000000000011', pg_temp.at(-1, '16:05'), pg_temp.at(-1, '16:05'));

insert into ledger_entries (id, type, source_id, order_id, memo, created_at) values
  ('01970000-0000-7000-8000-000000000801', 'laundry_earned',  '01970000-0000-7000-8000-000000002466', '01970000-0000-7000-8000-000000002466', 'TY-2466 ready',     pg_temp.at(-1, '13:10')),
  ('01970000-0000-7000-8000-000000000802', 'order_delivered', '01970000-0000-7000-8000-000000002466', '01970000-0000-7000-8000-000000002466', 'TY-2466 delivered', pg_temp.at(-1, '16:05')),
  ('01970000-0000-7000-8000-000000000803', 'payment',         '01970000-0000-7000-8000-000000000701', '01970000-0000-7000-8000-000000002466', 'TY-2466 cash',      pg_temp.at(-1, '16:05')),
  -- TY-2463 and TY-2468 are washed: 250 for En-Nour, 300 for Al-Baraka.
  ('01970000-0000-7000-8000-000000000804', 'laundry_earned',  '01970000-0000-7000-8000-000000002463', '01970000-0000-7000-8000-000000002463', 'TY-2463 ready',     pg_temp.at(0, '12:40')),
  ('01970000-0000-7000-8000-000000000805', 'laundry_earned',  '01970000-0000-7000-8000-000000002468', '01970000-0000-7000-8000-000000002468', 'TY-2468 ready',     pg_temp.at(0, '13:00'));

-- Plus is debit, minus is credit. Each entry adds up to zero, which the database checks at commit.
insert into ledger_lines (entry_id, account_id, amount) values
  ('01970000-0000-7000-8000-000000000801', '01970000-0000-7000-8000-000000000605',  310),
  ('01970000-0000-7000-8000-000000000801', '01970000-0000-7000-8000-000000000621', -310),
  ('01970000-0000-7000-8000-000000000802', '01970000-0000-7000-8000-000000000603',  328),
  ('01970000-0000-7000-8000-000000000802', '01970000-0000-7000-8000-000000000604', -328),
  ('01970000-0000-7000-8000-000000000803', '01970000-0000-7000-8000-000000000611',  328),
  ('01970000-0000-7000-8000-000000000803', '01970000-0000-7000-8000-000000000603', -328),
  ('01970000-0000-7000-8000-000000000804', '01970000-0000-7000-8000-000000000605',  250),
  ('01970000-0000-7000-8000-000000000804', '01970000-0000-7000-8000-000000000621', -250),
  ('01970000-0000-7000-8000-000000000805', '01970000-0000-7000-8000-000000000605',  300),
  ('01970000-0000-7000-8000-000000000805', '01970000-0000-7000-8000-000000000622', -300);

commit;
