-- Explicit id: there's no unique constraint on (user_id, lab_location_id), so
-- without an explicit id `INSERT IGNORE` can't dedupe and re-running this file
-- would add duplicates every time.
INSERT IGNORE INTO `user_lab_location_mappings`
  (`id`, `user_id`, `lab_location_id`, `voided`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 1, 1, 0, 1, NOW(), NOW());
