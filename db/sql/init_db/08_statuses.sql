-- `id` 2 ("pending") and `id` 9 ("specimen-not-collected") must keep these exact ids:
-- tests.status_id and orders.status_id default to 2 and 9 respectively at the schema
-- level (see db/migrate/20240220075640_add_status_id_to_orders_and_tests.rb).
INSERT IGNORE INTO `statuses`
  (`id`, `name`, `retired`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 'not-received', 0, 1, NOW(), NOW()),
  (2, 'pending', 0, 1, NOW(), NOW()),
  (3, 'started', 0, 1, NOW(), NOW()),
  (4, 'completed', 0, 1, NOW(), NOW()),
  (5, 'verified', 0, 1, NOW(), NOW()),
  (6, 'voided', 0, 1, NOW(), NOW()),
  (7, 'not-done', 0, 1, NOW(), NOW()),
  (8, 'test-rejected', 0, 1, NOW(), NOW()),
  (9, 'specimen-not-collected', 0, 1, NOW(), NOW()),
  (10, 'specimen-accepted', 0, 1, NOW(), NOW()),
  (11, 'specimen-rejected', 0, 1, NOW(), NOW());
