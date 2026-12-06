# frozen_string_literal: true

# Records whether a result's machine name was fetched from the machine ('auto') or typed in ('manual')
class AddMachineNameSourceToTestResults < ActiveRecord::Migration[7.0]
  def change
    return if column_exists?(:test_results, :machine_name_source)

    add_column :test_results, :machine_name_source, :string, limit: 10
  end
end
