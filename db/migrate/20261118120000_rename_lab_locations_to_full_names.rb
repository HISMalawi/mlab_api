# frozen_string_literal: true

# Gives lab locations their full names: the three known locations get their official names and any other location
# whose name ends with the word "Lab" gets "Laboratory" instead. Safe to run where some locations were already
# renamed by hand, and a rename is skipped when another location already has the new name.
class RenameLabLocationsToFullNames < ActiveRecord::Migration[7.0]
  # Plain model so the renames are not affected by the app model's default scope, validations or callbacks
  class MigrationLabLocation < ActiveRecord::Base
    self.table_name = 'lab_locations'
  end

  RENAMES = {
    'Main Lab' => 'Main Laboratory',
    'Cancer Lab' => 'National Cancer Center',
    'Paediatric Lab' => 'Paediatric Laboratory'
  }.freeze

  # "Lab" as the last word of the name (not e.g. "Microlab")
  ENDS_WITH_LAB = /(\A|\s)lab\z/i

  def up
    RENAMES.each { |from, to| rename(from, to) }

    MigrationLabLocation.where('name LIKE ?', '%lab').pluck(:name).uniq.each do |name|
      rename(name, name.sub(/lab\z/i, 'Laboratory')) if name.match?(ENDS_WITH_LAB)
    end
  end

  # Only the three known locations are renamed back; for any other location it is not known whether "Laboratory"
  # was added by this migration, so those keep their new names.
  def down
    RENAMES.each { |from, to| rename(to, from) }
  end

  private

  def rename(from, to)
    locations = MigrationLabLocation.where(name: from)
    return unless locations.exists?

    if MigrationLabLocation.where(name: to).exists?
      say "Skipped renaming lab location '#{from}' to '#{to}': a lab location named '#{to}' already exists"
      return
    end

    say "Renaming lab location '#{from}' to '#{to}'"
    locations.update_all(name: to, updated_date: Time.current)
  end
end
