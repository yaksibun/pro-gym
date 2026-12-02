-- Make your account the super admin (run after schema.sql).
--
-- 1. Supabase → Authentication → Users → Add user → Create new user.
--    Enter an email and a password and tick "Auto Confirm User".
-- 2. Put the same email in place of YOUR_EMAIL below and run this query.
-- 3. Put the email and password in env.json:
--      "SUPABASE_ADMIN_EMAIL": "...", "SUPABASE_ADMIN_PASSWORD": "..."

insert into public.admins (user_id, full_name, is_super)
select id, 'Zal egasi', true
from auth.users
where email = 'YOUR_EMAIL'
on conflict (user_id) do update set is_super = true;

-- Should return one row:
select a.full_name, a.is_super, u.email
from public.admins a join auth.users u on u.id = a.user_id;

