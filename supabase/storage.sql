-- Storage for member cards (run after schema.sql). Safe to run again.
-- Private bucket: files are reachable only through these rules
-- (admins in the app) or the service role (the Telegram bot).

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('member-cards', 'member-cards', false, 1048576, array['image/png'])
on conflict (id) do nothing;

drop policy if exists "member cards: admins read" on storage.objects;
create policy "member cards: admins read" on storage.objects for select to authenticated
  using (bucket_id = 'member-cards' and public.is_admin());

drop policy if exists "member cards: admins add" on storage.objects;
create policy "member cards: admins add" on storage.objects for insert to authenticated
  with check (bucket_id = 'member-cards' and public.is_admin());

drop policy if exists "member cards: admins replace" on storage.objects;
create policy "member cards: admins replace" on storage.objects for update to authenticated
  using (bucket_id = 'member-cards' and public.is_admin())
  with check (bucket_id = 'member-cards' and public.is_admin());
