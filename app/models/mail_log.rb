# frozen_string_literal: true

class MailLog < ApplicationRecord
  STATUSES = %w[pending queued sent failed].freeze

  validates :recipients, :subject, :mail_type, :request_payload, presence: true
  validates :status, inclusion: { in: STATUSES }
end