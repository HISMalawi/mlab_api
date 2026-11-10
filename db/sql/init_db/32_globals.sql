-- The local site's own facility identity. OrderService#create_encounter does
-- Global.find(encounter[:sending_facility]) to resolve the site placing the
-- order (id 1 by convention, e.g. the frontend's default 'sending_facility'),
-- so at least one row must exist for order creation to work at all.
--
-- Matches "Bwaila Hospital" / "BWL" from mlab_bwaila, and row 1 of the facilities
-- list in 31_facilities.sql — CUSTOMIZE THIS after install (GlobalController
-- exposes CRUD for it) if this isn't actually your site.
INSERT IGNORE INTO `globals`
  (`id`, `name`, `code`, `address`, `phone`, `district`, `retired`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 'Bwaila Hospital', 'BWL', 'P.O Box 1274, Lilongwe', '+265888622433', 'Lilongwe', 0, 1, NOW(), NOW());
