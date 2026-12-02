-- Daily VIP reminders at 10:00 Tashkent (05:00 UTC). Run after the bot is deployed.
-- Do not paste this template: `make bot-cron-sql` writes supabase/.local/telegram_cron.sql
-- with your CRON_SECRET filled in.
create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.unschedule(jobid) from cron.job where jobname = 'pro-gym-vip-reminders';

select cron.schedule('pro-gym-vip-reminders', '0 5 * * *', $job$
  select net.http_post(
    url := 'https://__SUPABASE_REF__.supabase.co/functions/v1/telegram-bot/reminders',
    headers := '{"content-type": "application/json", "x-cron-secret": "__CRON_SECRET__"}'::jsonb,
    body := '{}'::jsonb,
    -- The bot may need a cold start; the 5 s default cut the call off.
    timeout_milliseconds := 30000
  );
$job$);
