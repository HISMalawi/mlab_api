INSERT IGNORE INTO `user_role_mappings`
  (`user_id`, `role_id`, `retired`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 1, 0, 1, NOW(), NOW());
