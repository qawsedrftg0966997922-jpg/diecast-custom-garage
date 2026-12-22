drop policy if exists "DCG posts visible by visibility" on public.dcg_posts;

create policy "DCG posts visible by visibility"
on public.dcg_posts
for select
to anon, authenticated
using (
  (status = 'published' and visibility = 'public')
  or user_id = (select auth.uid())
  or (
    visibility = 'followers'
    and status = 'published'
    and exists (
      select 1
      from public.dcg_follows f
      where f.follower_id = (select auth.uid())
        and f.following_id = dcg_posts.user_id
    )
    and not private.dcg_is_blocked_between(dcg_posts.user_id)
  )
);
