-- Only for disposable test databases. Keep the approved snapshot and reviews
-- intact and exercise the same finite runtime expiry gate on every run.
DO $$
BEGIN
  UPDATE appsea.source_policy_versions
     SET expires_at = clock_timestamp() + interval '1 day'
   WHERE source_id = 'manual-owner-import'
     AND policy_version = 'manual-owner-import-v3'
     AND policy_state = 'approved';
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Missing approved manual import fixture';
  END IF;
END $$;
