# frozen_string_literal: true

# The tests search matches the words typed against the first, middle and last name of a patient. The first and
# last name are indexed, without an index on the middle name the whole table is scanned.
class AddMiddleNameIndexToPeople < ActiveRecord::Migration[7.0]
  def change
    return if index_exists?(:people, :middle_name)

    add_index :people, :middle_name
  end
end
