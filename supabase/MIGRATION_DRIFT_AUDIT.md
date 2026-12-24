# Supabase Migration Drift Audit

Audit date: 2026-12-24

## Current finding

- Applied migrations reported by the connected Supabase project: 41
- SQL files currently present in `supabase/migrations/`: 30
- Exact version matches: 18
- Applied database versions without an exact same-version repository filename: 23
- Repository SQL filenames without an exact same-version entry in the database migration history: 12

This is a filename/version inventory only. It does **not** prove that a similarly named SQL file is or is not equivalent to an applied database migration.

## Applied versions missing an exact repository filename

- `20261218041548 extend_collection_details_and_private_photos`
- `20261218043555 add_profile_bio_and_visibility`
- `20261218050629 expand_curated_model_catalog_20261218`
- `20261218062213 expand_dcg_voting_center`
- `20261218062221 enable_dcg_poll_image_uploads`
- `20261218062322 add_dcg_poll_ranking_points`
- `20261218062403 validate_dcg_ranking_positions`
- `20261218073532 dcg_community_platform_foundation`
- `20261218073624 dcg_achievements_and_monthly_challenges`
- `20261218073805 restrict_internal_security_definer_functions`
- `20261218073812 dcg_announcements_and_error_reporting`
- `20261218073902 expand_dcg_poll_categories`
- `20261218073924 dcg_marketplace_transaction_reviews`
- `20261218073940 show_completed_marketplace_records`
- `20261218073956 add_dcg_member_level_names`
- `20261218074734 dcg_collection_photo_albums`
- `20261218074827 fix_public_collection_photo_storage_policy`
- `20261218091745 restrict_pending_model_catalog_visibility`
- `20261218093023 prevent_duplicate_poll_ranking_positions`
- `20261219030204 enforce_member_blocks_across_social_interactions`
- `20261219044451 allow_followers_to_read_and_comment_on_followers_posts`
- `20261222032609 enforce_event_rsvp_capacity`
- `20261222032638 validate_poll_selection_limits`

## Repository files without an exact same-version database entry

- `20261217_add_model_number.sql`
- `20261218050730_expand_curated_model_catalog.sql`
- `20261218051000_expand_more_curated_catalog.sql`
- `20261218074200_dcg_collection_photo_albums.sql`
- `20261218074300_fix_public_collection_photo_storage_policy.sql`
- `20261218143000_expand_dcg_voting_center.sql`
- `20261218143100_enable_dcg_poll_image_uploads.sql`
- `20261218143200_add_dcg_poll_ranking_points.sql`
- `20261218143300_validate_dcg_ranking_positions.sql`
- `20261218163500_add_missing_foreign_key_indexes.sql`
- `20261218164500_optimize_admin_rls_claim_checks.sql`
- `20261218_extend_collection_details_and_private_photos.sql`

## Safe handling

1. Do not reset production migration history or replay SQL against production just to make filenames match.
2. Do not rename or timestamp-shift migration files until their SQL content has been compared with the actual applied migration and schema.
3. Recover the original SQL for each missing applied version from trusted Git history or an authoritative backup.
4. Compare repository-only migrations against the live schema and migration history before deciding whether they were applied under a different version.
5. After reconciliation, validate a fresh disposable database before any production migration operation.

No database migration history or production data was modified during this audit.
