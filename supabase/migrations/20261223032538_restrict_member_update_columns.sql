-- Limit recipients to marking messages as read; prevent editing sender/content/recipient.
drop policy if exists "DCG recipients mark messages read" on public.dcg_messages;
create policy "DCG recipients mark messages read"
  on public.dcg_messages for update to authenticated
  using ((select auth.uid()) = recipient_id)
  with check ((select auth.uid()) = recipient_id);
revoke update on public.dcg_messages from anon, authenticated, public;
grant update (read_at) on public.dcg_messages to authenticated;

-- Notifications are user-readable and only their read marker is mutable.
drop policy if exists "DCG users update own notifications" on public.dcg_notifications;
create policy "DCG users update own notifications"
  on public.dcg_notifications for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke update on public.dcg_notifications from anon, authenticated, public;
grant update (read_at) on public.dcg_notifications to authenticated;

-- RSVP and trade-review editing is not offered by the site; use delete/recreate flows.
drop policy if exists "DCG members update own RSVP" on public.dcg_event_rsvps;
revoke update on public.dcg_event_rsvps from anon, authenticated, public;

drop policy if exists "DCG reviewers edit own reviews" on public.dcg_trade_reviews;
revoke update on public.dcg_trade_reviews from anon, authenticated, public;
