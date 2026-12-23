-- Preserve existing member/admin access while avoiding overlapping ALL policies.
-- Admin authority remains based exclusively on trusted app_metadata.role.
-- This removes redundant permissive-policy evaluation without widening member access.
do $$
declare
  v_admin constant text := '((select auth.jwt()) -> ''app_metadata'' ->> ''role'') = ''admin''';
begin
  -- Announcements/challenges already include admins in their public-read policies.
  execute 'drop policy if exists "DCG admins manage announcements" on public.dcg_announcements';
  execute 'drop policy if exists "DCG admins insert announcements" on public.dcg_announcements';
  execute 'drop policy if exists "DCG admins update announcements" on public.dcg_announcements';
  execute 'drop policy if exists "DCG admins delete announcements" on public.dcg_announcements';
  execute 'create policy "DCG admins insert announcements" on public.dcg_announcements for insert to authenticated with check (' || v_admin || ')';
  execute 'create policy "DCG admins update announcements" on public.dcg_announcements for update to authenticated using (' || v_admin || ') with check (' || v_admin || ')';
  execute 'create policy "DCG admins delete announcements" on public.dcg_announcements for delete to authenticated using (' || v_admin || ')';

  execute 'drop policy if exists "DCG admins manage challenges" on public.dcg_challenges';
  execute 'drop policy if exists "DCG admins insert challenges" on public.dcg_challenges';
  execute 'drop policy if exists "DCG admins update challenges" on public.dcg_challenges';
  execute 'drop policy if exists "DCG admins delete challenges" on public.dcg_challenges';
  execute 'create policy "DCG admins insert challenges" on public.dcg_challenges for insert to authenticated with check (' || v_admin || ')';
  execute 'create policy "DCG admins update challenges" on public.dcg_challenges for update to authenticated using (' || v_admin || ') with check (' || v_admin || ')';
  execute 'create policy "DCG admins delete challenges" on public.dcg_challenges for delete to authenticated using (' || v_admin || ')';
end $$;

-- Events: merge trusted admin access into each existing member action.
drop policy if exists "DCG admins manage events" on public.dcg_events;
drop policy if exists "DCG events public read" on public.dcg_events;
drop policy if exists "DCG members create events" on public.dcg_events;
drop policy if exists "DCG organizers update own events" on public.dcg_events;
drop policy if exists "DCG organizers delete own events" on public.dcg_events;
create policy "DCG events public read" on public.dcg_events for select to anon,authenticated
using (
  status='published' or created_by=(select auth.uid())
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG members create events" on public.dcg_events for insert to authenticated
with check (
  (created_by=(select auth.uid()) and status='draft')
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG organizers update own events" on public.dcg_events for update to authenticated
using (created_by=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin')
with check (created_by=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
create policy "DCG organizers delete own events" on public.dcg_events for delete to authenticated
using (created_by=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');

-- Marketplace: retain public listing visibility and owner controls; admins moderate all rows.
drop policy if exists "DCG admins manage marketplace" on public.dcg_marketplace_listings;
drop policy if exists "DCG marketplace listings public read" on public.dcg_marketplace_listings;
drop policy if exists "DCG users create own marketplace listings" on public.dcg_marketplace_listings;
drop policy if exists "DCG users update own marketplace listings" on public.dcg_marketplace_listings;
drop policy if exists "DCG users delete own marketplace listings" on public.dcg_marketplace_listings;
create policy "DCG marketplace listings public read" on public.dcg_marketplace_listings for select to anon,authenticated
using (
  status=any(array['刊登中','已成交']) or user_id=(select auth.uid())
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG users create own marketplace listings" on public.dcg_marketplace_listings for insert to authenticated
with check (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
create policy "DCG users update own marketplace listings" on public.dcg_marketplace_listings for update to authenticated
using (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin')
with check (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
create policy "DCG users delete own marketplace listings" on public.dcg_marketplace_listings for delete to authenticated
using (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');

-- Model catalog: members submit/edit/delete pending rows; admins can review and manage every row.
drop policy if exists "DCG admins manage model catalog" on public.dcg_model_catalog;
drop policy if exists "DCG approved catalog rows or own submissions visible" on public.dcg_model_catalog;
drop policy if exists "DCG members submit pending catalog rows" on public.dcg_model_catalog;
drop policy if exists "DCG members edit own pending catalog rows" on public.dcg_model_catalog;
drop policy if exists "DCG members delete own pending catalog rows" on public.dcg_model_catalog;
create policy "DCG approved catalog rows or own submissions visible" on public.dcg_model_catalog for select to anon,authenticated
using (
  status='approved' or submitted_by=(select auth.uid())
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG members submit pending catalog rows" on public.dcg_model_catalog for insert to authenticated
with check (
  (submitted_by=(select auth.uid()) and status='pending')
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG members edit own pending catalog rows" on public.dcg_model_catalog for update to authenticated
using (
  (submitted_by=(select auth.uid()) and status='pending')
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
)
with check (
  (submitted_by=(select auth.uid()) and status='pending')
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG members delete own pending catalog rows" on public.dcg_model_catalog for delete to authenticated
using (
  (submitted_by=(select auth.uid()) and status='pending')
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);

-- Member posts: merge admin access into the existing visibility and ownership policies.
drop policy if exists "DCG admins manage posts" on public.dcg_posts;
drop policy if exists "DCG member posts visible by visibility" on public.dcg_posts;
drop policy if exists "DCG members create posts" on public.dcg_posts;
drop policy if exists "DCG members update own posts" on public.dcg_posts;
drop policy if exists "DCG members delete own posts" on public.dcg_posts;
create policy "DCG member posts visible by visibility" on public.dcg_posts for select to authenticated
using (
  ((status='published' and visibility='public')
   or user_id=(select auth.uid())
   or (visibility='followers' and status='published'
       and exists(select 1 from public.dcg_follows f
                  where f.follower_id=(select auth.uid()) and f.following_id=dcg_posts.user_id)
       and not private.dcg_is_blocked_between(user_id)))
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG members create posts" on public.dcg_posts for insert to authenticated
with check (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
create policy "DCG members update own posts" on public.dcg_posts for update to authenticated
using (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin')
with check (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
create policy "DCG members delete own posts" on public.dcg_posts for delete to authenticated
using (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');

-- Work photos: replace the owner ALL policy with command-specific policies;
-- the existing public-read policy remains the single SELECT policy.
drop policy if exists "DCG owners manage work photos" on public.dcg_work_photos;
drop policy if exists "DCG owners add work photos" on public.dcg_work_photos;
drop policy if exists "DCG owners update work photos" on public.dcg_work_photos;
drop policy if exists "DCG owners delete work photos" on public.dcg_work_photos;
create policy "DCG owners add work photos" on public.dcg_work_photos for insert to authenticated
with check (
  user_id=(select auth.uid())
  and exists(select 1 from public.dcg_works w where w.id=dcg_work_photos.work_id and w.user_id=(select auth.uid()))
);
create policy "DCG owners update work photos" on public.dcg_work_photos for update to authenticated
using (user_id=(select auth.uid()))
with check (
  user_id=(select auth.uid())
  and exists(select 1 from public.dcg_works w where w.id=dcg_work_photos.work_id and w.user_id=(select auth.uid()))
);
create policy "DCG owners delete work photos" on public.dcg_work_photos for delete to authenticated
using (user_id=(select auth.uid()));

-- Works: public/owner visibility plus admin moderation; members retain ownership controls.
drop policy if exists "DCG admins manage works" on public.dcg_works;
drop policy if exists "DCG works public read" on public.dcg_works;
drop policy if exists "DCG members create own works" on public.dcg_works;
drop policy if exists "DCG members update own works" on public.dcg_works;
drop policy if exists "DCG members delete own works" on public.dcg_works;
create policy "DCG works public read" on public.dcg_works for select to anon,authenticated
using (
  status='published' or user_id=(select auth.uid())
  or ((select auth.jwt())->'app_metadata'->>'role')='admin'
);
create policy "DCG members create own works" on public.dcg_works for insert to authenticated
with check (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
create policy "DCG members update own works" on public.dcg_works for update to authenticated
using (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin')
with check (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
create policy "DCG members delete own works" on public.dcg_works for delete to authenticated
using (user_id=(select auth.uid()) or ((select auth.jwt())->'app_metadata'->>'role')='admin');
