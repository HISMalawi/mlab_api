-- Minimal data required to log in to a fresh installation: one admin user.
-- Username: admin
-- Password: Admin@123 (change this after first login)
INSERT IGNORE INTO `users`
  (`id`, `person_id`, `username`, `password`, `voided`, `creator`, `created_date`, `updated_date`, `is_active`, `sign_in_count`)
VALUES
  (1, 1, 'admin', '$2a$12$06oPJ4TG5YNRFTnZl4GWgusJR3CGvYs3cy7m.UUbdcB/5sWHRXnH6', 0, 1, NOW(), NOW(), 0, 0);
