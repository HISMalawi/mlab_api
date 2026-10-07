class ExpiredStockWriteOffJob
  include Sidekiq::Job

  SYSTEM_USERNAME = 'administrator'

  def perform
    User.current = User.find_by!(username: SYSTEM_USERNAME)

    expired_stock_transactions = StockManagement::ExpiredStockWriteOffService.call
    return if expired_stock_transactions.empty?

    ExpiredStockWriteOffNlimsNotificationJob.perform_async(
      expired_stock_transactions.map do |transaction|
        transaction.attributes.as_json.merge('stock_item_name' => transaction.stock.stock_item.name)
      end
    )
  ensure
    User.current = nil
  end
end