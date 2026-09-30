# frozen_string_literal: true

class CreatePrintLayouts < ActiveRecord::Migration[7.0]
  def change
    create_table :print_layouts do |t|
      t.string :name, null: false
      t.string :layout_type, null: false # 'a4', 'thermal_80mm', 'thermal_110mm'
      t.text :template_config
      t.string :target_test_type
      t.boolean :is_default, default: false
      t.integer :voided, default: 0
      t.bigint :voided_by
      t.string :voided_reason
      t.datetime :voided_date
      t.bigint :creator
      t.datetime :created_date
      t.datetime :updated_date
      t.bigint :updated_by

      t.timestamps
    end

    add_index :print_layouts, :layout_type
    add_index :print_layouts, :target_test_type
    add_index :print_layouts, :is_default
  end
end