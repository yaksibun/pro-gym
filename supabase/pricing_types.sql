-- Pricing update, step 1 of 2. Run it as its own query, before pricing.sql:
-- a new enum value has to be committed before anything can use it.
-- Safe to run again.

alter type public.plan_type add value if not exists 'monthly';
alter type public.visit_kind add value if not exists 'monthly';
alter type public.visit_kind add value if not exists 'trial';
alter type public.payment_purpose add value if not exists 'monthly_new';
alter type public.payment_purpose add value if not exists 'monthly_renewal';

do $$ begin create type public.gender as enum ('male', 'female');
exception when duplicate_object then null; end $$;
