# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::MailLogs', type: :request do
  let(:callback_token) { 'facility-callback-token' }

  before do
    allow(YAML).to receive(:load_file).and_call_original
    allow(YAML).to receive(:load_file)
      .with(Rails.root.join('config/application.yml'))
      .and_return('nlims_service' => { 'callback_token' => callback_token })
  end

  describe 'POST /api/v1/mail_logs/:id/delivery_status' do
    it 'records an authenticated sent callback' do
      mail_log = queued_mail_log
      delivered_at = '2026-10-07T18:30:00Z'

      post "/api/v1/mail_logs/#{mail_log.id}/delivery_status",
           params: { status: 'sent', delivered_at: delivered_at },
           headers: { 'token' => callback_token }

      expect(response).to have_http_status(:ok)
      expect(mail_log.reload).to have_attributes(status: 'sent', sent_at: Time.iso8601(delivered_at))
    end

    it 'records an authenticated failed callback' do
      mail_log = queued_mail_log

      post "/api/v1/mail_logs/#{mail_log.id}/delivery_status",
           params: { status: 'failed', delivered_at: '2026-10-07T18:30:00Z', error_message: 'SMTP failed' },
           headers: { 'token' => callback_token }

      expect(response).to have_http_status(:ok)
      expect(mail_log.reload).to have_attributes(status: 'failed', error_message: 'SMTP failed')
      expect(mail_log.failed_at).to be_present
    end

    it 'rejects missing or invalid callback tokens' do
      post "/api/v1/mail_logs/#{queued_mail_log.id}/delivery_status",
           params: { status: 'sent', delivered_at: '2026-10-07T18:30:00Z' }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'rejects invalid state transitions' do
      mail_log = queued_mail_log
      mail_log.update!(status: 'sent', sent_at: Time.current)

      post "/api/v1/mail_logs/#{mail_log.id}/delivery_status",
           params: { status: 'failed', delivered_at: '2026-10-07T18:30:00Z' },
           headers: { 'token' => callback_token }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(mail_log.reload.status).to eq('sent')
    end
  end

  describe 'POST /api/v1/mail_logs/:id/retry_delivery' do
    it 'retries a failed mail log' do
      mail_log = queued_mail_log
      mail_log.update!(status: 'failed', failed_at: Time.current)
      allow_any_instance_of(Api::V1::MailLogsController).to receive(:authorize_request).and_return(true)
      allow(Nlims::ExpiredStockWriteOffNotificationService).to receive(:retry).with(mail_log).and_return(mail_log)

      post "/api/v1/mail_logs/#{mail_log.id}/retry_delivery"

      expect(response).to have_http_status(:ok)
      expect(Nlims::ExpiredStockWriteOffNotificationService).to have_received(:retry).with(mail_log)
    end
  end

  def queued_mail_log
    MailLog.create!(
      recipients: ['manager@example.org'],
      subject: 'Expired stock write-off: 1 item(s)',
      mail_type: 'expired_stock_write_off',
      status: 'queued',
      request_payload: { 'mail_log_id' => 1 },
      queued_at: Time.current
    )
  end
end