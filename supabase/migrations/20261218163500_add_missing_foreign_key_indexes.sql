-- Add indexes for foreign keys flagged by Supabase performance advisor.
-- These indexes improve joins and parent-row delete/update checks without changing access policies.
create index if not exists dcg_announcements_created_by_idx on public.dcg_announcements (created_by);
create index if not exists dcg_blocks_blocked_id_idx on public.dcg_blocks (blocked_id);
create index if not exists dcg_challenge_entries_user_id_idx on public.dcg_challenge_entries (user_id);
create index if not exists dcg_challenge_entries_work_id_idx on public.dcg_challenge_entries (work_id);
create index if not exists dcg_challenges_created_by_idx on public.dcg_challenges (created_by);
create index if not exists dcg_error_reports_user_id_idx on public.dcg_error_reports (user_id);
create index if not exists dcg_event_rsvps_user_id_idx on public.dcg_event_rsvps (user_id);
create index if not exists dcg_events_created_by_idx on public.dcg_events (created_by);
create index if not exists dcg_marketplace_listings_user_id_idx on public.dcg_marketplace_listings (user_id);
create index if not exists dcg_member_achievements_achievement_id_idx on public.dcg_member_achievements (achievement_id);
create index if not exists dcg_notifications_actor_id_idx on public.dcg_notifications (actor_id);
create index if not exists dcg_poll_comments_user_id_idx on public.dcg_poll_comments (user_id);
create index if not exists dcg_poll_selections_ballot_poll_idx on public.dcg_poll_selections (ballot_id, poll_id);
create index if not exists dcg_post_comments_parent_id_idx on public.dcg_post_comments (parent_id);
create index if not exists dcg_post_comments_user_id_idx on public.dcg_post_comments (user_id);
create index if not exists dcg_post_likes_user_id_idx on public.dcg_post_likes (user_id);
create index if not exists dcg_posts_user_id_idx on public.dcg_posts (user_id);
create index if not exists dcg_reports_reporter_id_idx on public.dcg_reports (reporter_id);
create index if not exists dcg_trade_reviews_reviewer_id_idx on public.dcg_trade_reviews (reviewer_id);
create index if not exists dcg_work_comments_parent_id_idx on public.dcg_work_comments (parent_id);
create index if not exists dcg_work_comments_user_id_idx on public.dcg_work_comments (user_id);
create index if not exists dcg_work_likes_user_id_idx on public.dcg_work_likes (user_id);
create index if not exists dcg_work_photos_user_id_idx on public.dcg_work_photos (user_id);
