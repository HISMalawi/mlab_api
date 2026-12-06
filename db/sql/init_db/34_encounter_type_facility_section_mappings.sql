-- Ties one representative ward to each of the 3 encounter types (id 2 = In
-- Patient -> Theatre, 13 = Out Patient -> OPD, 15 = Referral -> Facilities),
-- so encounter creation has a sane default facility_section to pick from.
-- Add more mappings per site as needed via the app.
--
-- Explicit ids: there's no unique constraint on (encounter_type_id,
-- facility_section_id), so without explicit ids `INSERT IGNORE` can't dedupe
-- and re-running this file would add duplicates every time.
INSERT IGNORE INTO `encounter_type_facility_section_mappings`
  (`id`, `encounter_type_id`, `facility_section_id`, `voided`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 2, 9, 0, 1, NOW(), NOW()),
  (2, 13, 6, 0, 1, NOW(), NOW()),
  (3, 15, 5, 0, 1, NOW(), NOW());
