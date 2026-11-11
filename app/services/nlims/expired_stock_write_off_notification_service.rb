# frozen_string_literal: true

module Nlims
  class ExpiredStockWriteOffNotificationService
    NOTIFICATION_KEY = 'expired_stock_write_off'
    SUBJECT_PREFIX = 'Expired stock write-off'

    def self.call(stock_transactions)
      recipients = MailingList.find_by!(notification_key: NOTIFICATION_KEY).recipient_emails
      return if recipients.empty?

      mail_log = MailLog.create!(
        recipients:,
        subject: "#{SUBJECT_PREFIX}: #{stock_transactions.count} item(s)",
        mail_type: NOTIFICATION_KEY,
        request_payload: { recipients:, stock_transactions: }
      )

      mail_log.update!(
        request_payload: {
          mail_log_id: mail_log.id,
          recipients:,
          stock_transactions:
        }
      )

      deliver(mail_log)
    end

    def self.retry(mail_log)
      raise ArgumentError, 'Only failed mail logs can be retried' unless mail_log.status == 'failed'

      deliver(mail_log)
    end

    def self.deliver(mail_log)
      nlims = Nlims::Sync.nlims_token
      return mark_failed(mail_log, 'Unable to authenticate with NLIMS') if nlims[:token].blank?

      response = RestClient::Request.execute(
        method: :post,
        url: "#{nlims[:base_url]}/api/v1/expired_stock_write_off_notifications",
        headers: { content_type: :json, accept: :json, 'token': nlims[:token].to_s },
        payload: mail_log.request_payload.to_json,
        timeout: 15,
        open_timeout: 15
      )

      return mark_failed(mail_log, "NLIMS returned HTTP #{response.code}") unless response.code == 202

      mail_log.update!(status: 'queued', queued_at: Time.current, error_message: nil)
      mail_log
    rescue RestClient::ExceptionWithResponse => error
      mark_failed(mail_log, "NLIMS returned HTTP #{error.http_code}: #{error.response}")
    rescue RestClient::Exceptions::OpenTimeout,
           RestClient::Exceptions::ReadTimeout,
           Errno::ECONNREFUSED,
           SocketError => error
      mark_failed(mail_log, error.message)
    end

    def self.mark_failed(mail_log, message)
      mail_log.update!(status: 'failed', failed_at: Time.current, error_message: message)
      mail_log
    end

    private_class_method :mark_failed
  end
end