class AddMaximumStockLevelToStocks < ActiveRecord::Migration[7.0]
  def change
    add_column :stocks, :maximum_stock_level, :integer
  end
end