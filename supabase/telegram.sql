-- Telegram bot support (run after schema.sql). Safe to run again.

-- Which Telegram chat belongs to a member (set when they share their phone).
alter table public.members add column if not exists telegram_chat_id bigint;
alter table public.members add column if not exists telegram_lang text check (telegram_lang in ('uz', 'ru'));
create index if not exists members_telegram_chat_idx on public.members (telegram_chat_id);

-- One row per reminder sent, so a reminder never goes out twice.
-- Only the bot (service role) touches it: RLS on, no policies.
create table if not exists public.telegram_notifications (
  member_id uuid not null references public.members (id) on delete cascade,
  kind      text not null check (kind in ('vip_3_days', 'vip_last_day')),
  for_date  date not null,
  sent_at   timestamptz not null default now(),
  primary key (member_id, kind, for_date)
);
alter table public.telegram_notifications enable row level security;

-- Members linked to Telegram whose VIP ends today or in 3 days (gym time).
-- The plan of the latest subscription names it in the message ("VIP", "Oylik").
-- Dropped first: a changed result type cannot be replaced in place.
drop function if exists public.vip_reminder_targets();
create function public.vip_reminder_targets()
returns table (member_id uuid, full_name text, chat_id bigint, lang text, ends date, days_left integer, plan_type text)
language sql stable security definer set search_path = '' as $$
  with today as (select (now() at time zone 'Asia/Tashkent')::date as d)
  select m.id, m.full_name, m.telegram_chat_id, m.telegram_lang,
         last.end_date, last.end_date - (select d from today), last.plan_type
  from public.members m
  join lateral (
    select s.end_date, p.type::text as plan_type
    from public.subscriptions s
    join public.plans p on p.id = s.plan_id
    where s.member_id = m.id
    order by s.end_date desc
    limit 1
  ) last on true
  where m.telegram_chat_id is not null
    and last.end_date - (select d from today) in (0, 3);
$$;
revoke all on function public.vip_reminder_targets() from public, anon, authenticated;
grant execute on function public.vip_reminder_targets() to service_role;
