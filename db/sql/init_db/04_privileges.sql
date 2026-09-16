-- Privileges are app-wide configuration, not per-site data.
INSERT IGNORE INTO `privileges`
  (`id`, `name`, `display_name`, `retired`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 'view_names', 'Can view patient names', 0, 1, NOW(), NOW()),
  (2, 'manage_patients', 'Can add patients', 0, 1, NOW(), NOW()),
  (3, 'receive_external_test', 'Can receive test requests', 0, 1, NOW(), NOW()),
  (4, 'request_test', 'Can request new test', 0, 1, NOW(), NOW()),
  (5, 'accept_test_specimen', 'Can accept test specimen', 0, 1, NOW(), NOW()),
  (6, 'reject_test_specimen', 'Can reject test specimen', 0, 1, NOW(), NOW()),
  (7, 'change_test_specimen', 'Can change test specimen', 0, 1, NOW(), NOW()),
  (8, 'start_test', 'Can start tests', 0, 1, NOW(), NOW()),
  (9, 'enter_test_results', 'Can enter tests results', 0, 1, NOW(), NOW()),
  (10, 'edit_test_results', 'Can edit test results', 0, 1, NOW(), NOW()),
  (11, 'verify_test_results', 'Can verify test results', 0, 1, NOW(), NOW()),
  (12, 'send_results_to_external_system', 'Can send test results to external systems', 0, 1, NOW(), NOW()),
  (13, 'refer_specimens', 'Can refer specimens', 0, 1, NOW(), NOW()),
  (14, 'manage_users', 'Can manage users', 0, 1, NOW(), NOW()),
  (15, 'manage_test_catalog', 'Can manage test catalog', 0, 1, NOW(), NOW()),
  (16, 'manage_lab_configurations', 'Can manage lab configurations', 0, 1, NOW(), NOW()),
  (17, 'view_reports', 'Can view reports', 0, 1, NOW(), NOW()),
  (18, 'manage_inventory', 'Can manage inventory', 0, 1, NOW(), NOW()),
  (19, 'request_topup', 'Can request top-up', 0, 1, NOW(), NOW()),
  (20, 'manage_qc', 'Can manage Quality Control', 0, 1, NOW(), NOW()),
  (21, 'void_test', 'Can void test', 0, 1, NOW(), NOW()),
  (22, 'ignore_test', 'Can claim test not done', 0, 1, NOW(), NOW()),
  (23, 'view_stock_management', 'Can view stock management', 0, 1, NOW(), NOW()),
  (24, 'manage_stock_management', 'Can manage stock management', 0, 1, NOW(), NOW());
