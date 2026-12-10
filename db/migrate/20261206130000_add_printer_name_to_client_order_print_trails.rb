# frozen_string_literal: true

# Records the printer each patient report was printed on, for auditing and to offer the user's last printer again
class AddPrinterNameToClientOrderPrintTrails < ActiveRecord::Migration[7.0]
  def change
    return if column_exists?(:client_order_print_trails, :printer_name)

    add_column :client_order_print_trails, :printer_name, :string
  end
end
