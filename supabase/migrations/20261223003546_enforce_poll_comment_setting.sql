-- Enforce the poll creator's comment setting at the database boundary.
-- The UI already hides the comment form when comments_enabled is false;
-- this policy prevents direct Data API inserts from bypassing that setting.
drop policy if exists "DCG members comment on public polls" on public.dcg_poll_comments;
create policy "DCG members comment on public polls"
on public.dcg_poll_comments
for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.dcg_polls p
    where p.id = dcg_poll_comments.poll_id
      and p.status <> 'draft'
      and p.comments_enabled = true
  )
);
