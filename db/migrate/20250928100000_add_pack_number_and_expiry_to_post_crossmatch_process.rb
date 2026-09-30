# frozen_string_literal: true

class AddPackNumberAndExpiryToPostCrossmatchProcess < ActiveRecord::Migration[7.0]
  def change
    add_column :post_crossmatch_processes, :pack_number, :string
    add_column :post_crossmatch_processes, :expiry_date, :datetime
    add_index :post_crossmatch_processes, :pack_number
  end
end