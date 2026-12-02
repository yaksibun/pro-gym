-- Pro Gym database schema (v1)
-- Run once in Supabase → SQL Editor → New query → paste → Run.
-- Safe to run again: everything is created only when missing.

-- ───────────────────────── Types ─────────────────────────
do $$ begin create type public.plan_type as enum ('daily', 'monthly', 'vip');
exception when duplicate_object then null; end $$;

do $$ begin create type public.payment_method as enum ('cash', 'card', 'click', 'payme');
exception when duplicate_object then null; end $$;

do $$ begin create type public.payment_purpose as enum ('daily_pass', 'vip_new', 'vip_renewal', 'monthly_new', 'monthly_renewal');
exception when duplicate_object then null; end $$;

do $$ begin create type public.check_in_method as enum ('qr_scan', 'search', 'kiosk', 'gym_qr');
exception when duplicate_object then null; end $$;

do $$ begin create type public.visit_kind as enum ('vip', 'monthly', 'daily', 'trial');
exception when duplicate_object then null; end $$;

-- ───────────────────────── Tables ─────────────────────────

-- Staff accounts. Exactly one super admin; other admins get permissions.
-- Permission keys: check_in, kiosk, daily_pass, members_edit, vip_sell,
-- payment_cancel, reports_view, settings_edit.
create table if not exists public.admins (
  user_id     uuid primary key references auth.users (id) on delete cascade,
  full_name   text not null,
  is_super    boolean not null default false,
  permissions text[] not null default '{}',
  created_at  timestamptz not null default now()
);
create unique index if not exists admins_one_super on public.admins ((true)) where is_super;

-- Tariffs. Prices in whole so'm: `price` for men, `price_female` for women.
-- visits_per_day null = unlimited.
create table if not exists public.plans (
  id               text primary key,
  type             public.plan_type not null unique,
  price            integer not null check (price >= 0),
  price_female     integer not null check (price_female >= 0),
  duration_days    integer check (duration_days > 0),
  visits_per_day   integer check (visits_per_day > 0),
  allowed_weekdays smallint[] not null default '{1,2,3,4,5,6,7}',
  updated_at       timestamptz not null default now()
);

create table if not exists public.members (
  id          uuid primary key default gen_random_uuid(),
  full_name   text not null check (length(trim(full_name)) > 0),
  phone       text not null check (phone ~ '^998[0-9]{9}$'),
  -- Value printed in the member's QR code.
  code        text not null unique
              default ('PG-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10))),
  -- Lower-case name with every Uzbek apostrophe variant (ʻ ʼ ‘ ’ `) turned into '.
  search_name text generated always as (lower(translate(full_name, 'ʻʼ‘’`', repeat(chr(39), 5)))) stored,
  created_at  timestamptz not null default now()
);
-- One member per phone number (see unique_members.sql).
create unique index if not exists members_phone_key on public.members (phone);
create index if not exists members_search_name_idx on public.members (search_name);

-- Paid VIP periods; both dates inclusive.
create table if not exists public.subscriptions (
  id         uuid primary key default gen_random_uuid(),
  member_id  uuid not null references public.members (id) on delete cascade,
  plan_id    text not null references public.plans (id),
  start_date date not null,
  end_date   date not null,
  created_at timestamptz not null default now(),
  check (end_date >= start_date)
);
create index if not exists subscriptions_member_idx on public.subscriptions (member_id);

create table if not exists public.visits (
  id          uuid primary key default gen_random_uuid(),
  member_id   uuid references public.members (id) on delete set null,
  member_name text,
  kind        public.visit_kind not null,
  method      public.check_in_method not null,
  visited_at  timestamptz not null default now(),
  -- Calendar day at the gym (set by the app), for "today" lists.
  visit_date  date not null,
  is_repeat   boolean not null default false,
  admin_id    uuid default auth.uid() references auth.users (id) on delete set null
);
create index if not exists visits_date_idx on public.visits (visit_date);
create index if not exists visits_member_date_idx on public.visits (member_id, visit_date);

create table if not exists public.payments (
  id        uuid primary key default gen_random_uuid(),
  member_id uuid references public.members (id) on delete set null,
  amount    integer not null check (amount >= 0),
  method    public.payment_method not null,
  purpose   public.payment_purpose not null,
  paid_at   timestamptz not null default now(),
  admin_id  uuid default auth.uid() references auth.users (id) on delete set null
);
create index if not exists payments_paid_at_idx on public.payments (paid_at);

-- Weekly opening hours; null opens/closes = closed that day.
create table if not exists public.schedule_week (
  weekday smallint primary key check (weekday between 1 and 7),
  opens   time,
  closes  time,
  check ((opens is null) = (closes is null)),
  check (opens is null or closes > opens)
);

-- Holidays and short days; override the weekly schedule.
create table if not exists public.special_days (
  date   date primary key,
  opens  time,
  closes time,
  note   text,
  check ((opens is null) = (closes is null))
);

-- ───────────────────────── Access helpers ─────────────────────────
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

create or replace function public.is_super_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admins where user_id = auth.uid() and is_super);
$$;

create or replace function public.has_permission(permission text)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.admins a
    where a.user_id = auth.uid() and (a.is_super or permission = any (a.permissions))
  );
$$;

-- ───────────────────────── Row level security ─────────────────────────
alter table public.admins        enable row level security;
alter table public.plans         enable row level security;
alter table public.members       enable row level security;
alter table public.subscriptions enable row level security;
alter table public.visits        enable row level security;
alter table public.payments      enable row level security;
alter table public.schedule_week enable row level security;
alter table public.special_days  enable row level security;

-- admins: everyone sees their own row; only the super admin manages staff.
drop policy if exists admins_read on public.admins;
create policy admins_read on public.admins for select to authenticated
  using (user_id = auth.uid() or public.is_super_admin());
drop policy if exists admins_manage on public.admins;
create policy admins_manage on public.admins for all to authenticated
  using (public.is_super_admin()) with check (public.is_super_admin());

-- settings: any admin reads, settings_edit changes.
drop policy if exists plans_read on public.plans;
create policy plans_read on public.plans for select to authenticated using (public.is_admin());
drop policy if exists plans_edit on public.plans;
create policy plans_edit on public.plans for all to authenticated
  using (public.has_permission('settings_edit')) with check (public.has_permission('settings_edit'));

drop policy if exists schedule_read on public.schedule_week;
create policy schedule_read on public.schedule_week for select to authenticated using (public.is_admin());
drop policy if exists schedule_edit on public.schedule_week;
create policy schedule_edit on public.schedule_week for all to authenticated
  using (public.has_permission('settings_edit')) with check (public.has_permission('settings_edit'));

drop policy if exists special_days_read on public.special_days;
create policy special_days_read on public.special_days for select to authenticated using (public.is_admin());
drop policy if exists special_days_edit on public.special_days;
create policy special_days_edit on public.special_days for all to authenticated
  using (public.has_permission('settings_edit')) with check (public.has_permission('settings_edit'));

-- members: any admin reads; adding needs members_edit (or daily_pass for
-- "save this walk-in"), editing needs members_edit.
drop policy if exists members_read on public.members;
create policy members_read on public.members for select to authenticated using (public.is_admin());
drop policy if exists members_insert on public.members;
create policy members_insert on public.members for insert to authenticated
  with check (public.has_permission('members_edit') or public.has_permission('daily_pass'));
drop policy if exists members_update on public.members;
create policy members_update on public.members for update to authenticated
  using (public.has_permission('members_edit')) with check (public.has_permission('members_edit'));

-- subscriptions: selling VIP needs vip_sell.
drop policy if exists subscriptions_read on public.subscriptions;
create policy subscriptions_read on public.subscriptions for select to authenticated using (public.is_admin());
drop policy if exists subscriptions_insert on public.subscriptions;
create policy subscriptions_insert on public.subscriptions for insert to authenticated
  with check (public.has_permission('vip_sell'));

-- visits: check_in or kiosk records entries; check_in may cancel one.
drop policy if exists visits_read on public.visits;
create policy visits_read on public.visits for select to authenticated using (public.is_admin());
drop policy if exists visits_insert on public.visits;
create policy visits_insert on public.visits for insert to authenticated
  with check (public.has_permission('check_in') or public.has_permission('kiosk'));
drop policy if exists visits_delete on public.visits;
create policy visits_delete on public.visits for delete to authenticated
  using (public.has_permission('check_in'));

-- payments: daily_pass for daily passes, vip_sell for VIP; payment_cancel deletes.
drop policy if exists payments_read on public.payments;
create policy payments_read on public.payments for select to authenticated using (public.is_admin());
drop policy if exists payments_insert on public.payments;
create policy payments_insert on public.payments for insert to authenticated
  with check (
    (purpose = 'daily_pass' and public.has_permission('daily_pass'))
    or (purpose <> 'daily_pass' and public.has_permission('vip_sell'))
  );
drop policy if exists payments_delete on public.payments;
create policy payments_delete on public.payments for delete to authenticated
  using (public.has_permission('payment_cancel'));

-- ───────────────────────── Realtime ─────────────────────────
-- The reception list updates live on every device.
do $$ begin alter publication supabase_realtime add table public.visits;
exception when duplicate_object then null; end $$;

-- ───────────────────────── Starting data ─────────────────────────
-- The gym's price list; the super admin changes it in the app.
-- Then run pricing_types.sql and pricing.sql (member numbers, gender, settings).
insert into public.plans (id, type, price, price_female, duration_days, visits_per_day, allowed_weekdays) values
  ('daily',   'daily',    25000,  20000, null, 1, '{1,2,3,4,5,6,7}'),
  ('monthly', 'monthly', 200000, 150000, 30,   1, '{1,2,3,4,5,6,7}'),
  ('vip',     'vip',     300000, 200000, 30,   1, '{1,2,3,4,5,6,7}')
on conflict (id) do nothing;

-- Monday–Saturday 07:00–22:00, Sunday closed.
insert into public.schedule_week (weekday, opens, closes) values
  (1, '07:00', '22:00'), (2, '07:00', '22:00'), (3, '07:00', '22:00'),
  (4, '07:00', '22:00'), (5, '07:00', '22:00'), (6, '07:00', '22:00'),
  (7, null, null)
on conflict (weekday) do nothing;
