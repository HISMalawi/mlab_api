# Initial data

These files seed a fresh, empty database (after `rails db:create && rails
db:migrate`, see `db/sql/skeleton/README.md`) with:

- `01`–`11`: the minimum needed to log in — one admin user (`admin` /
  `Admin@123`), a department, a lab location, and the Superadmin role with every
  privilege. See the comments in each file for details.
- `12`–`25`: the test catalog — specimens, drugs, organisms, departments, test
  types, test indicators (with ranges), expected turnaround times, lab test sites
  and test panels, plus the mapping tables between them. This is a snapshot of
  whatever `ProcessTestCatalogService` (`POST .../sync_test_catalog`) last synced
  from NLIMS into the database it was dumped from — see
  `app/services/process_test_catalog_service.rb`.
- `26`: rejection/status reasons (`StatusReason`) offered when voiding or rejecting
  a test or order. Not part of the NLIMS test catalog sync, so it's dumped and
  regenerated separately — see below.
- `27`–`31`: remaining generic, cross-site reference data found in `mlab_bwaila` —
  diseases (surveillance), encounter types, preference definitions, priorities,
  and the national facility referral list. `creator`/`updated_by` are normalized
  to the seed admin (id 1) since the real staff ids that created them in
  `mlab_bwaila` don't exist on a fresh install.

### What was deliberately left out of mlab_bwaila's other tables

`mlab_bwaila` has several more tables that looked like candidates but turned out to
be specific to that one site, not general reference data — seeding them would make
every fresh install claim to be Bwaila Hospital:

- `globals` — Bwaila Hospital's own name/address/phone/code. Every site must set
  this for itself.
- `printers`, `instruments`, `instrument_test_type_mappings` — Bwaila's physical
  hardware (specific printers/analyzers, including IP addresses).
- `facility_sections`, `encounter_type_facility_section_mappings` — Bwaila's own
  ward/section layout (CWC, CW HDU, Theatre, etc.).
- `attributes`, `test_type_attributes` — custom fields Bwaila added to the "TB
  Tests" test type for Malawi's National TB Program reporting. This is a
  judgment call, not a hard site-identity issue like the others — if a future
  install wants that same TB customization, it's worth revisiting.
- `app_settings` — mostly environment config (e.g. whether Elasticsearch is
  available), not lookup data; `rails db:seed` already seeds the two
  general-purpose entries.
- `report_caches` — cached report output, not reference data.

Everything else in `mlab_bwaila` (`clients`, `orders`, `tests`, `people` beyond the
admin, etc.) is patient/transactional data and was never a candidate.

Files are numbered to control load order (`bin/initialize_db.sh` loads them in name
order), though `FOREIGN_KEY_CHECKS` is also disabled per-file so strict ordering
isn't required — the numbers mainly document which tables depend on which.

`test_catalog_sync_trails` and `test_catalog_versions` (the sync run bookkeeping,
not catalog data) are deliberately not seeded, so a freshly-installed site's first
real sync starts from a clean slate rather than inheriting another site's sync
history.

## Regenerating the test catalog files (12–25)

Do this after running a real test catalog sync against a database whose catalog you
want to become the new baseline — e.g. after `POST .../sync_test_catalog` has
populated `test_types`, `specimen`, `organisms`, etc. Replace `SOURCE_DB` below with
that database's name; `PASSWORD` is whatever's in your `config/database.yml`.

```bash
for t in departments specimen drugs organisms drug_organism_mappings lab_test_sites \
         test_indicators test_types test_type_indicator_mappings test_indicator_ranges \
         expected_tats specimen_test_type_mappings test_type_lab_test_sites \
         test_panels test_type_panel_mappings; do
  mysqldump --no-create-info --compact --extended-insert --complete-insert \
    -u root -p SOURCE_DB "$t" | sed 's/^INSERT INTO/INSERT IGNORE INTO/' > "/tmp/${t}.sql"
done
```

Then prepend a short comment header (see any existing `12`–`25` file for the
format) and drop each one into `db/sql/init_db/` under its existing numbered
filename, keeping `departments` merged into `06_departments.sql` rather than a
separate file (it's shared with the login-only seed data in `01`–`11`).

Test against a throwaway database before committing — see
`db/sql/skeleton/README.md` for how to spin one up.

## Regenerating the status reasons file (26)

```bash
mysqldump --no-create-info --compact --extended-insert --complete-insert \
  -u root -p SOURCE_DB status_reasons | sed 's/^INSERT INTO/INSERT IGNORE INTO/' > /tmp/status_reasons.sql
```

Then prepend a comment header and save as `26_status_reasons.sql`, same as above.
