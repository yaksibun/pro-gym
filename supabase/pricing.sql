-- Pricing update, step 2 of 2 (after pricing_types.sql): prices for men and
-- women, the monthly plan, member numbers for the kiosk and the free first
-- visit. Safe to run again; no data is removed.

-- ───────────────────────── Members ─────────────────────────
-- Gender picks the price. Null only for members added before this update.
alter table public.members add column if not exists gender public.gender;

-- A unique number the member types at the kiosk (and sees on their card).
create sequence if not exists public.member_no_seq start 1001;
alter table public.members add column if not exists member_no integer
  not null default nextval('public.member_no_seq');
alter sequence public.member_no_seq owned by public.members.member_no;
create unique index if not exists members_member_no_key on public.members (member_no);

-- ───────────────────────── Plans ─────────────────────────
-- `price` stays the men's price, so older app versions keep working.
alter table public.plans add column if not exists price_female integer check (price_female >= 0);
update public.plans set price_female = price where price_female is null;
alter table public.plans alter column price_female set not null;

-- The gym's price list. Only the old placeholder prices are replaced, so a
-- price the super admin has already changed is kept.
update public.plans set price = 25000, price_female = 20000
  where id = 'daily' and price = 30000 and price_female = 30000;
update public.plans set price = 300000, price_female = 200000
  where id = 'vip' and price = 350000 and price_female = 350000;

-- How many entries one subscription gives; null = no limit (VIP).
alter table public.plans add column if not exists visits_per_period integer check (visits_per_period > 0);

-- Monthly: valid 30 days, 13 entries ("every other day": ~26 open days / 2).
-- Used up early, the member pays again.
insert into public.plans (id, type, price, price_female, duration_days, visits_per_day, visits_per_period, allowed_weekdays)
values ('monthly', 'monthly', 200000, 150000, 30, 1, 13, '{1,2,3,4,5,6,7}')
on conflict (id) do nothing;
-- A fresh install's schema.sql adds the plan before the limit column exists.
update public.plans set visits_per_period = 13 where id = 'monthly' and visits_per_period is null;

-- ───────────────────────── Visits ─────────────────────────
-- The subscription an entry used, to count a monthly plan's entries.
alter table public.visits add column if not exists subscription_id uuid
  references public.subscriptions (id) on delete set null;
create index if not exists visits_subscription_idx on public.visits (subscription_id) where subscription_id is not null;

-- Prices are the owner's decision: only the super admin changes plans.
drop policy if exists plans_edit on public.plans;
create policy plans_edit on public.plans for all to authenticated
  using (public.is_super_admin()) with check (public.is_super_admin());

-- ───────────────────────── Gym switches ─────────────────────────
create table if not exists public.gym_settings (
  id               boolean primary key default true check (id),
  first_visit_free boolean not null default true,
  updated_at       timestamptz not null default now()
);
insert into public.gym_settings (id) values (true) on conflict (id) do nothing;

alter table public.gym_settings enable row level security;
drop policy if exists gym_settings_read on public.gym_settings;
create policy gym_settings_read on public.gym_settings for select to authenticated
  using (public.is_admin());
drop policy if exists gym_settings_edit on public.gym_settings;
create policy gym_settings_edit on public.gym_settings for update to authenticated
  using (public.is_super_admin()) with check (public.is_super_admin());

-- ───────────────────────── Free first visit ─────────────────────────
-- At most one free visit per member.
create unique index if not exists visits_one_trial on public.visits (member_id) where kind = 'trial';

-- ───────────────────────── Member list ─────────────────────────
-- New columns go last: a view can only grow at the end.
create or replace view public.member_overview with (security_invoker = true) as
select m.id,
       m.full_name,
       m.phone,
       m.code,
       m.created_at,
       m.telegram_chat_id is not null as telegram_linked,
       (select max(s.end_date) from public.subscriptions s where s.member_id = m.id) as vip_until,
       (select max(v.visited_at) from public.visits v where v.member_id = m.id) as last_visit_at,
       m.member_no,
       m.gender,
       (select p.type from public.subscriptions s join public.plans p on p.id = s.plan_id
        where s.member_id = m.id order by s.end_date desc limit 1) as plan_type
from public.members m;

grant select on public.member_overview to authenticated;
