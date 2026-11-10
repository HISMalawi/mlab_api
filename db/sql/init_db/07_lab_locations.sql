-- `id` 1 must be "Main Lab": tests.lab_location_id, clients.lab_location_id and
-- home_dashboard_reports.lab_location_id all default to 1 at the schema level
-- (see db/migrate/20240415081357_add_lab_location_to_tests.rb and siblings).
INSERT IGNORE INTO `lab_locations`
  (`id`, `name`, `voided`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 'Main Lab', 0, 1, NOW(), NOW()),
  (2, 'Cancer Lab', 0, 1, NOW(), NOW()),
  (3, 'Paediatric Lab', 0, 1, NOW(), NOW());
