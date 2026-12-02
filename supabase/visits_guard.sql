-- Entry guard: the database has the last word on each recorded entry.
-- Run after schema.sql. Safe to run again.
--
-- 1. visit_date is the gym's calendar day (Tashkent) of visited_at, whatever
--    time zone the device that recorded it was set to.
-- 2. When two devices check the same member in at the same moment, the
--    second entry is stored as a repeat, so the member is counted once.

create or replace function public.visits_before_insert()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.visit_date := (new.visited_at at time zone 'Asia/Tashkent')::date;

  if new.member_id is not null and not new.is_repeat then
    -- Serialise entries of one member on one day.
    perform pg_advisory_xact_lock(hashtextextended(new.member_id::text || new.visit_date::text, 0));
    if exists (
      select 1 from public.visits v
      where v.member_id = new.member_id and v.visit_date = new.visit_date and not v.is_repeat
    ) then
      new.is_repeat := true;
    end if;
  end if;

  return new;
end $$;

drop trigger if exists visits_before_insert on public.visits;
create trigger visits_before_insert before insert on public.visits
  for each row execute function public.visits_before_insert();
