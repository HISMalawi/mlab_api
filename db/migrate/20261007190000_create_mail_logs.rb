# frozen_string_literal: true

class CreateMailLogs < ActiveRecord::Migration[7.0]
  def change
    create_table :mail_logs do |t|
      t.json :recipients, null: false
      t.string :subject, null: false
      t.string :mail_type, null: false
      t.string :status, null: false, default: 'pending'
      t.text :error_message
      t.json :request_payload, null: false
      t.datetime :queued_at
      t.datetime :sent_at
      t.datetime :failed_at

      t.timestamps
    end

    add_index :mail_logs, :status
    add_index :mail_logs, :mail_type
  end
end