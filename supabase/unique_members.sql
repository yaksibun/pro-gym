-- One member per phone number: the same person cannot be added twice (and
-- so cannot get a second free first visit). Run after pricing.sql.
-- Creating the index fails while two members share a number: merge them first.
-- Safe to run again.
create unique index if not exists members_phone_key on public.members (phone);

-- The unique index serves phone lookups; the old plain one is redundant.
drop index if exists public.members_phone_idx;
