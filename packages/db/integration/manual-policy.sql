-- Disposable databases only. The repository URL changed in the v3 JSON after
-- its original review. Give the exact current snapshot its own synthetic review.
DO $$
DECLARE
  fixture_hash constant text := 'b766d9c97ffd30474c8a2cd68414d01c4e217e021b858f6ebd17368742694aa7';
  fixture_time constant timestamptz := clock_timestamp();
BEGIN
  UPDATE appsea.source_policy_versions
     SET policy_state = 'pending_review', content_hash = fixture_hash
   WHERE source_id = 'manual-owner-import'
     AND policy_version = 'manual-owner-import-v3'
     AND policy_state = 'approved'
     AND appsea.source_policy_has_complete_reviews(source_id, policy_version, content_hash);
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Missing approved manual import fixture';
  END IF;

  INSERT INTO appsea.source_policy_reviews
    (review_id, source_id, policy_version, decision, reviewer,
     reviewer_identity, reviewer_role, independence_attested,
     approval_reference, notes, content_hash, reviewed_at, recorded_at)
  VALUES
    ('review:manual-fixture', 'manual-owner-import', 'manual-owner-import-v3',
     'approved', 'Fixture reviewer', 'fixture-reviewer@example.invalid',
     'independent_operator', true, 'ticket:manual-fixture',
     ARRAY['Synthetic import test only'], fixture_hash, fixture_time, fixture_time);

  UPDATE appsea.source_policy_versions
     SET policy_state = 'approved', reviewed_at = fixture_time,
         expires_at = fixture_time + interval '1 day'
   WHERE source_id = 'manual-owner-import'
     AND policy_version = 'manual-owner-import-v3';
END $$;
