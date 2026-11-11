# frozen_string_literal: true

class AddVoidableFieldsToMailingListMemberships < ActiveRecord::Migration[7.0]
  TABLES = %i[mailing_list_user_memberships mailing_list_role_memberships].freeze

  def up
    TABLES.each do |table|
      add_column table, :voided_by, :bigint unless column_exists?(table, :voided_by)
      add_column table, :voided_reason, :string unless column_exists?(table, :voided_reason)
      add_column table, :voided_date, :datetime unless column_exists?(table, :voided_date)

      add_index table, :voided_by unless index_exists?(table, :voided_by)
      add_foreign_key table, :users, column: :voided_by unless foreign_key_exists?(table, :users, column: :voided_by)
    end
  end

  def down
    TABLES.each do |table|
      remove_foreign_key table, column: :voided_by if foreign_key_exists?(table, :users, column: :voided_by)
      remove_index table, :voided_by if index_exists?(table, :voided_by)
      remove_column table, :voided_by if column_exists?(table, :voided_by)
      remove_column table, :voided_reason if column_exists?(table, :voided_reason)
      remove_column table, :voided_date if column_exists?(table, :voided_date)
    end
  end
end
