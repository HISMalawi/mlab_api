INSERT IGNORE INTO `user_lab_location_mappings`
  (`user_id`, `lab_location_id`, `voided`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 1, 0, 1, NOW(), NOW());
