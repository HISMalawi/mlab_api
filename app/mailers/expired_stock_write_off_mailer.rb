# app/mailers/expired_stock_write_off_mailer.rb
class ExpiredStockWriteOffMailer < ApplicationMailer
  def notification(stock_transactions)
    @stock_transactions = stock_transactions
    recipients = MailingList.find_by!(notification_key: "expired_stock_write_off").recipient_emails
    return if recipients.empty?

    mail(
      to: recipients,
      subject: "Expired stock write-off: #{stock_transactions.count} item(s)"
    )
  end
end