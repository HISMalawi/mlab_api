class AddUniqueIndexToStockItemsProductCode < ActiveRecord::Migration[7.0]
  def change
    add_index :stock_items, :product_code, unique: true
  end
end