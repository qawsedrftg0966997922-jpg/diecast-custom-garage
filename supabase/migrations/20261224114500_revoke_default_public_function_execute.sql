-- Secure-by-default for future functions created by postgres:
-- browser roles receive EXECUTE only when a function is intentionally exposed.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres
REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC, anon, authenticated;
