drop policy if exists "DCG posts visible by visibility" on public.dcg_posts;
drop policy if exists "DCG public posts visible" on public.dcg_posts;
drop policy if exists "DCG member posts visible by visibility" on public.dcg_posts;

create policy "DCG public posts visible"
on public.dcg_posts
for select
to anon
using (status = 'published' and visibility = 'public');

create policy "DCG member posts visible by visibility"
on public.dcg_posts
for select
to authenticated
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

drop policy if exists "DCG post comments visible to post audience" on public.dcg_post_comments;
drop policy if exists "DCG public post comments visible" on public.dcg_post_comments;
drop policy if exists "DCG member post comments visible to audience" on public.dcg_post_comments;

create policy "DCG public post comments visible"
on public.dcg_post_comments
for select
to anon
using (
  exists (
    select 1
    from public.dcg_posts p
    where p.id = dcg_post_comments.post_id
      and p.status = 'published'
      and p.visibility = 'public'
  )
);

create policy "DCG member post comments visible to audience"
on public.dcg_post_comments
for select
to authenticated
using (
  exists (
    select 1
    from public.dcg_posts p
    where p.id = dcg_post_comments.post_id
      and p.status = 'published'
      and (
        p.visibility = 'public'
        or (
          p.visibility = 'followers'
          and exists (
            select 1
            from public.dcg_follows f
            where f.follower_id = (select auth.uid())
              and f.following_id = p.user_id
          )
          and not private.dcg_is_blocked_between(p.user_id)
        )
      )
  )
);
