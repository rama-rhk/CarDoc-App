-- Public bucket for images used in auth emails (logo). SPEC §3 «رسالة رمز الدخول».
-- public = true: files are readable by URL. No storage.objects policies are added,
-- so the app (anon/authenticated) cannot upload, change or delete files here.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('email-assets', 'email-assets', true, 1048576, array['image/png'])
on conflict (id) do nothing;
