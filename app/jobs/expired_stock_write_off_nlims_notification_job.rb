# frozen_string_literal: true

class ExpiredStockWriteOffNlimsNotificationJob
  include Sidekiq::Job

  def perform(stock_transactions)
    Nlims::ExpiredStockWriteOffNotificationService.call(stock_transactions)
  end
end