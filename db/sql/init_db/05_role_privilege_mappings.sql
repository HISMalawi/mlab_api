-- Grant the Superadmin role every privilege so the seeded admin user has full access.
INSERT IGNORE INTO `role_privilege_mappings`
  (`role_id`, `privilege_id`, `voided`, `creator`, `created_date`, `updated_date`)
SELECT 1, `id`, 0, 1, NOW(), NOW() FROM `privileges`;
