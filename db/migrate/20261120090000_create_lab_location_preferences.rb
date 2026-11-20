# frozen_string_literal: true

# Settings that differ per lab location (e.g. whether cross-match results need the ABO results first)
class CreateLabLocationPreferences < ActiveRecord::Migration[7.0]
  def change
    create_table :lab_location_preferences do |t|
      t.references :lab_location, null: false, foreign_key: true
      t.string :name, null: false
      t.string :value
      t.integer :voided, default: 0, null: false
      t.bigint :voided_by
      t.string :voided_reason
      t.datetime :voided_date
      t.bigint :creator
      t.datetime :created_date, null: false
      t.datetime :updated_date, null: false
      t.bigint :updated_by
    end

    add_index :lab_location_preferences, %i[lab_location_id name], unique: true
    add_foreign_key :lab_location_preferences, :users, column: :creator
    add_foreign_key :lab_location_preferences, :users, column: :updated_by
    add_foreign_key :lab_location_preferences, :users, column: :voided_by
  end
end
