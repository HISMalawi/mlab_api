# db/migrate/XXXXXXXXXXXXXX_create_mailing_lists.rb
class CreateMailingLists < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :email, :string
    add_index :users, :email, unique: true

    create_table :mailing_lists do |t|
      t.string :name, null: false
      t.string :notification_key, null: false
      t.integer :voided, default: 0, null: false
      t.bigint :creator
      t.datetime :created_date, null: false
      t.datetime :updated_date, null: false
      t.bigint :updated_by
    end

    add_index :mailing_lists, :name, unique: true
    add_index :mailing_lists, :notification_key, unique: true
    add_foreign_key :mailing_lists, :users, column: :creator
    add_foreign_key :mailing_lists, :users, column: :updated_by

    create_table :mailing_list_user_memberships do |t|
      t.references :mailing_list, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :voided, default: 0, null: false
      t.bigint :creator
      t.datetime :created_date, null: false
      t.datetime :updated_date, null: false
      t.bigint :updated_by
    end

    add_index :mailing_list_user_memberships,
              %i[mailing_list_id user_id],
              unique: true,
              name: "index_mailing_list_user_memberships_uniqueness"

    create_table :mailing_list_role_memberships do |t|
      t.references :mailing_list, null: false, foreign_key: true
      t.references :role, null: false, foreign_key: true
      t.integer :voided, default: 0, null: false
      t.bigint :creator
      t.datetime :created_date, null: false
      t.datetime :updated_date, null: false
      t.bigint :updated_by
    end

    add_index :mailing_list_role_memberships,
              %i[mailing_list_id role_id],
              unique: true,
              name: "index_mailing_list_role_memberships_uniqueness"
  end
end