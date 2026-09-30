# frozen_string_literal: true

class EnhancePrintersForDualFormat < ActiveRecord::Migration[7.0]
  def change
    add_column :printers, :printer_type, :string, default: 'laser', null: false
    add_column :printers, :paper_width, :integer
    add_column :printers, :is_adhesive, :boolean, default: false
    add_column :printers, :ip_address, :string
    add_column :printers, :port, :integer, default: 9100
    add_column :printers, :location, :string
    
    # Add index for faster lookups by printer type
    add_index :printers, :printer_type
    add_index :printers, :location
  end
end