-- Minimal data required to log in to a fresh installation: one admin person.
-- `voided` must be 0, not NULL: VoidableRecord's default_scope is `where(voided: 0)`,
-- which excludes NULL rows (and any join through them, like User.joins(:person)).
INSERT IGNORE INTO `people`
  (`id`, `first_name`, `middle_name`, `last_name`, `sex`, `voided`, `creator`, `created_date`, `updated_date`)
VALUES
  (1, 'System', NULL, 'Administrator', 'M', 0, 1, NOW(), NOW());
