-- Explicit id: there's no unique constraint on (user_id, department_id), so
-- without an explicit id `INSERT IGNORE` can't dedupe and re-running this file
-- would add duplicates every time.
INSERT IGNORE INTO `user_department_mappings`
  (`id`, `user_id`, `department_id`, `retired`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 1, 1, 0, 1, NOW(), NOW());
