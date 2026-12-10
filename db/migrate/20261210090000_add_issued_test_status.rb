# frozen_string_literal: true

# Adds the "issued" test status: a verified cross-match whose blood has been collected from the lab
class AddIssuedTestStatus < ActiveRecord::Migration[7.0]
  # Plain model so the insert is not affected by the app model's callbacks
  class MigrationStatus < ActiveRecord::Base
    self.table_name = 'statuses'
  end

  def up
    return if MigrationStatus.exists?(name: 'issued')

    MigrationStatus.create!(name: 'issued', retired: 0, creator: 1, created_date: Time.now, updated_date: Time.now)
  end

  def down
    MigrationStatus.where(name: 'issued').delete_all
  end
end
