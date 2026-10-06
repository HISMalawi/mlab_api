# frozen_string_literal: true

# Bootstraps a brand new, empty database with the full table/view structure that the
# existing migrations built up over time, instead of replaying all of them one by one
# (some of the oldest migrations only make sense against a database that already had
# the legacy iBLIS structure in place).
#
# Hooking into `db:migrate` (rather than shipping this as a migration file) matters:
# the Rails migrator snapshots the list of already-applied versions once, at the start
# of the `db:migrate` run, so a migration that inserts rows into `schema_migrations`
# mid-run has no effect on that same run. Loading the skeleton as a prerequisite task
# runs it before the migrator takes that snapshot, so the normal migrations that
# follow correctly see the squashed versions as already applied.
namespace :db do
  desc 'Load db/sql/skeleton/schema_skeleton.sql into a brand new, empty database'
  task load_schema_skeleton: :environment do
    Db::SchemaSkeleton.load!
  end
end

Rake::Task['db:migrate'].enhance(['db:load_schema_skeleton'])

module Db
  # See db/sql/skeleton/README.md for how schema_skeleton.sql and
  # squashed_versions.txt are generated.
  module SchemaSkeleton
    SKELETON_FILE = Rails.root.join('db/sql/skeleton/schema_skeleton.sql')
    SQUASHED_VERSIONS_FILE = Rails.root.join('db/sql/skeleton/squashed_versions.txt')

    module_function

    def load!
      return if existing_installation?

      puts "Loading schema skeleton from #{SKELETON_FILE}"
      load_skeleton_sql
      mark_squashed_versions_as_migrated
    end

    def existing_installation?
      ActiveRecord::Base.connection.data_source_exists?('people')
    end

    def load_skeleton_sql
      config = ActiveRecord::Base.connection_db_config.configuration_hash
      command = [
        'mysql',
        '--host', config[:host].to_s,
        '--port', config[:port].to_s,
        '--user', config[:username].to_s,
        config[:database].to_s
      ]
      env = config[:password].present? ? { 'MYSQL_PWD' => config[:password].to_s } : {}

      IO.popen(env, command, 'w') { |io| io.write(File.read(SKELETON_FILE)) }
      raise "Failed to load schema skeleton from #{SKELETON_FILE}" unless $?.success?

      ActiveRecord::Base.connection.reconnect!
      ActiveRecord::Base.connection.schema_cache.clear!
    end

    def mark_squashed_versions_as_migrated
      ActiveRecord::SchemaMigration.create_table
      versions = File.readlines(SQUASHED_VERSIONS_FILE).map(&:strip).reject(&:empty?)
      versions.each do |version|
        ActiveRecord::Base.connection.execute(
          "INSERT IGNORE INTO schema_migrations (version) VALUES ('#{version}')"
        )
      end
    end
  end
end
