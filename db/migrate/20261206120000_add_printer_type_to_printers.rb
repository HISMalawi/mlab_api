# frozen_string_literal: true

# A printer is either an A4 printer or a thermal (receipt) printer such as the EPSON TM-T20
class AddPrinterTypeToPrinters < ActiveRecord::Migration[7.0]
  def up
    if column_exists?(:printers, :printer_type)
      # Databases that ran the earlier dual-format printing migration use laser/thermal_80mm/thermal_110mm
      change_column :printers, :printer_type, :string, default: 'a4', null: false
      execute "UPDATE printers SET printer_type = 'thermal' WHERE printer_type LIKE 'thermal%'"
      execute "UPDATE printers SET printer_type = 'a4' WHERE printer_type <> 'thermal'"
    else
      add_column :printers, :printer_type, :string, default: 'a4', null: false
    end
  end

  def down
    remove_column :printers, :printer_type
  end
end
