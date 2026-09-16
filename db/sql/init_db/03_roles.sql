-- Roles are app-wide configuration, not per-site data. "Superadmin" is referenced by
-- name in app code (e.g. UserManagement and the MapPrivileToRole migration), so it
-- must exist with this exact name. Names (including the "Lab Manager " trailing
-- space and lowercase "lab attendant") match mlab_bwaila exactly.
--
-- `rails db:seed` (part of the standard install, see README.md) adds three more
-- roles on top of this (Nurse, Clinician, Doctor) as ids 11-13, matching
-- mlab_bwaila exactly.
INSERT IGNORE INTO `roles`
  (`id`, `name`, `retired`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 'Superadmin', 0, 1, NOW(), NOW()),
  (2, 'Technologist', 0, 1, NOW(), NOW()),
  (3, 'Receptionist', 0, 1, NOW(), NOW()),
  (4, 'Supervisor', 0, 1, NOW(), NOW()),
  (5, 'Technician', 0, 1, NOW(), NOW()),
  (6, 'Lab Assistant', 0, 1, NOW(), NOW()),
  (7, 'Lab Manager ', 0, 1, NOW(), NOW()),
  (8, 'Superuser', 0, 1, NOW(), NOW()),
  (9, 'LIMS Secreteriat', 0, 1, NOW(), NOW()),
  (10, 'lab attendant', 0, 1, NOW(), NOW());
