# frozen_string_literal: true

module Nlims
  class ExpiredStockWriteOffNotificationService
    NOTIFICATION_KEY = 'expired_stock_write_off'

    def self.call(stock_transactions)
      nlims = Nlims::Sync.nlims_token
      return if nlims[:token].blank?

      recipients = MailingList.find_by!(notification_key: NOTIFICATION_KEY).recipient_emails
      return if recipients.empty?

      RestClient::Request.execute(
        method: :post,
        url: "#{nlims[:base_url]}/api/v1/expired_stock_write_off_notifications",
        headers: { content_type: :json, accept: :json, 'token': nlims[:token].to_s },
        payload: { recipients:, stock_transactions: }.to_json
      )
    end
  end
end