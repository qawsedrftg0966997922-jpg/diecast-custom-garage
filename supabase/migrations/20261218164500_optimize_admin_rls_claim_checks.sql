-- Cache the admin JWT claim once per statement in RLS policies.
-- Authorization remains based exclusively on trusted app_metadata.role.
alter policy "DCG admins manage announcements" on public.dcg_announcements
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "DCG published announcements public read" on public.dcg_announcements
  using (is_published = true or created_by = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

alter policy "DCG admins manage challenges" on public.dcg_challenges
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "DCG published challenges public read" on public.dcg_challenges
  using (status = any (array['published'::text, 'closed'::text]) or created_by = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

alter policy "DCG admins manage error reports" on public.dcg_error_reports
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "DCG users read own error reports" on public.dcg_error_reports
  using (user_id = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

alter policy "DCG admins manage events" on public.dcg_events
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "DCG admins manage marketplace" on public.dcg_marketplace_listings
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "DCG admins manage model catalog" on public.dcg_model_catalog
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "DCG admins manage posts" on public.dcg_posts
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

alter policy "DCG admins review reports" on public.dcg_reports
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
alter policy "DCG reporters read own reports" on public.dcg_reports
  using (reporter_id = (select auth.uid()) or ((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');

alter policy "DCG admins manage works" on public.dcg_works
  using (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin')
  with check (((select auth.jwt()) -> 'app_metadata' ->> 'role') = 'admin');
