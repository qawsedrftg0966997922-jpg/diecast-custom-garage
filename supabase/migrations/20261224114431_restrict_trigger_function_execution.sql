-- These SECURITY DEFINER routines are trigger-only and must not be callable
-- directly by browser-facing roles. Trigger execution remains attached to its tables.
REVOKE EXECUTE ON FUNCTION private.dcg_award_collection_badges() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION private.dcg_enforce_event_rsvp_capacity() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION private.dcg_prevent_capacity_below_registrations() FROM PUBLIC, anon, authenticated;
REVOKE EXECUTE ON FUNCTION private.dcg_validate_poll_selection() FROM PUBLIC, anon, authenticated;

-- Future private functions must receive explicit EXECUTE grants when required.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA private
REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC, anon, authenticated;
