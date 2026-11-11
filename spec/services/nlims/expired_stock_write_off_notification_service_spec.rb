# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Nlims::ExpiredStockWriteOffNotificationService do
  let(:stock_transactions) { [{ 'stock_id' => 1, 'lot' => 'LOT-1' }] }
  let(:mailing_list) { instance_double(MailingList, recipient_emails: ['manager@example.org']) }

  before do
    allow(MailingList).to receive(:find_by!).and_return(mailing_list)
    allow(Nlims::Sync).to receive(:nlims_token).and_return(
      token: 'nlims-token',
      base_url: 'http://nlims.example'
    )
  end

  it 'marks the mail log queued when NLIMS returns 202' do
    allow(RestClient::Request).to receive(:execute).and_return(instance_double(RestClient::Response, code: 202))

    mail_log = described_class.call(stock_transactions)

    expect(mail_log).to have_attributes(status: 'queued', recipients: ['manager@example.org'])
    expect(mail_log.queued_at).to be_present
    expect(mail_log.request_payload['mail_log_id']).to eq(mail_log.id)
  end

  it 'marks the mail log failed when NLIMS rejects the request' do
    allow(RestClient::Request).to receive(:execute).and_return(instance_double(RestClient::Response, code: 422))

    mail_log = described_class.call(stock_transactions)

    expect(mail_log).to have_attributes(status: 'failed', error_message: 'NLIMS returned HTTP 422')
    expect(mail_log.failed_at).to be_present
  end

  it 'marks the mail log failed when NLIMS cannot be reached' do
    allow(RestClient::Request).to receive(:execute).and_raise(Errno::ECONNREFUSED)

    mail_log = described_class.call(stock_transactions)

    expect(mail_log.status).to eq('failed')
    expect(mail_log.failed_at).to be_present
  end

  it 'reuses the saved request payload when retrying a failed log' do
    mail_log = MailLog.create!(
      recipients: ['manager@example.org'],
      subject: 'Expired stock write-off: 1 item(s)',
      mail_type: 'expired_stock_write_off',
      status: 'failed',
      request_payload: { 'mail_log_id' => 99, 'recipients' => ['manager@example.org'] }
    )
    allow(RestClient::Request).to receive(:execute).and_return(instance_double(RestClient::Response, code: 202))

    described_class.retry(mail_log)

    expect(mail_log).to have_attributes(status: 'queued', request_payload: { 'mail_log_id' => 99, 'recipients' => ['manager@example.org'] })
  end
end