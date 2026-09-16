INSERT IGNORE INTO `user_department_mappings`
  (`user_id`, `department_id`, `retired`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 1, 0, 1, NOW(), NOW());
