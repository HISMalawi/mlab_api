# Schema skeleton

`schema_skeleton.sql` is a structure-only (`--no-data`) dump of the full table/view
structure that the migrations up to and including
`db/migrate/20260623044011_add_index_to_client_i_dentifier.rb` produce.
`squashed_versions.txt` lists the version of every one of those migrations, one per
line.

`lib/tasks/schema_skeleton.rake` loads this dump into any database that doesn't have
it yet as a prerequisite of `rails db:migrate`, and marks the versions in
`squashed_versions.txt` as already applied — so `rails db:create && rails db:migrate`
brings a brand new, empty database straight to the current schema in one step, instead
of replaying 160+ migrations (some of which only make sense against a database that
already had the legacy iBLIS structure in place). Databases that already have tables
are left untouched.

A few migrations also seed specific rows that later migrations rely on as fixed
defaults (e.g. `lab_locations` id 1 = "Main Lab", `statuses` id 2 = "pending",
`privileges` ids 25-26 = "view_stock_management"/"manage_stock_management"). Since
squashed migrations never run their `up` method on a fresh install, those rows are
recreated by the matching file in `db/sql/init_db/` instead — see the comments in
those files for which migration each one stands in for.

`squashed_versions.txt` must be kept in sync with `db/migrate/` by version string,
not by migration content: `20261000173004_add_privilege_metadata.rb` and
`20261001074823_map_privile_to_role.rb` are the same two data-only migrations that
used to be dated `20250708073004`/`20250708074823` — when a migration file gets
renamed/re-timestamped, its old version falls out of `squashed_versions.txt` and
needs to be swapped for the new one (step 3 below does this correctly either way,
since it just re-lists whatever's on disk).

## Regenerating after adding new migrations

You only need to do this once in a while, to fold newly-added migrations into the
skeleton so fresh installs stay fast. It's optional — new migrations left out of the
skeleton still run normally on top of it, they just replay individually instead of
being squashed.

1. Make sure your development database (`mlab_bwaila` by default) is fully migrated:
   `bundle exec rails db:migrate`.
2. Re-dump the structure, excluding the two tables Rails manages itself:
   ```bash
   mysqldump --no-data --routines --triggers --events --skip-comments \
     --ignore-table=mlab_bwaila.schema_migrations \
     --ignore-table=mlab_bwaila.ar_internal_metadata \
     -u root -p mlab_bwaila > db/sql/skeleton/schema_skeleton.sql
   ```
3. Regenerate the version list from the migration files on disk:
   ```bash
   ls db/migrate | sed -E 's/_.*//' | sort > db/sql/skeleton/squashed_versions.txt
   ```
4. Test against a throwaway empty database before committing, e.g.:
   ```bash
   mysql -u root -p -e "CREATE DATABASE mlab_skeleton_test"
   DATABASE_URL="mysql2://root:PASSWORD@127.0.0.1:3306/mlab_skeleton_test" \
     RAILS_ENV=development bundle exec rails db:migrate
   ```
