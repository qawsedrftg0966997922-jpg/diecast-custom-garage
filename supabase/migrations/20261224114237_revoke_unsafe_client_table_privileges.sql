-- Browser-facing roles only need row-level CRUD privileges used by DCG.
-- Remove administrative table privileges that bypass RLS or are not needed by clients.
REVOKE TRUNCATE, REFERENCES, TRIGGER, MAINTAIN
ON ALL TABLES IN SCHEMA public
FROM anon, authenticated, PUBLIC;

-- Keep future public tables from inheriting those unnecessary privileges.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
REVOKE TRUNCATE, REFERENCES, TRIGGER, MAINTAIN ON TABLES
FROM anon, authenticated, PUBLIC;
