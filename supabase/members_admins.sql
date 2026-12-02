-- Members list and admin management (run after schema.sql and telegram.sql). Safe to run again.

-- Admin emails, shown in the admins list (auth.users is not readable from the app).
alter table public.admins add column if not exists email text;
update public.admins a set email = u.email
from auth.users u
where u.id = a.user_id and a.email is null;

-- One row per member for the Members screen: VIP end and last visit.
-- security_invoker: the caller's RLS applies, so only admins see rows.
-- First version of the list view; pricing.sql extends it. Created only when
-- missing, so running this file again never drops pricing.sql's columns.
do $view$ begin
  if not exists (select 1 from pg_views where schemaname = 'public' and viewname = 'member_overview') then
    execute $sql$
      create view public.member_overview with (security_invoker = true) as
      select m.id,
             m.full_name,
             m.phone,
             m.code,
             m.created_at,
             m.telegram_chat_id is not null as telegram_linked,
             (select max(s.end_date) from public.subscriptions s where s.member_id = m.id) as vip_until,
             (select max(v.visited_at) from public.visits v where v.member_id = m.id) as last_visit_at
      from public.members m;
    $sql$;
  end if;
end $view$;

grant select on public.member_overview to authenticated;
