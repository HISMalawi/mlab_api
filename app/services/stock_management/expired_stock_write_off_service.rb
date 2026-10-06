module StockManagement
    class ExpiredStockWriteOffService
        EXPIRY_REASON = 'Expired'
        AUTOMATED_NOTES = 'System automated expiry write-off'

        class << self 
            def call
                stock_transactions = expired_lots

                stock_transactions.each do |stock_transaction|
                    StockManagement::StockMovementService.stock_adjustment(
                        stock_transaction.stock_id,
                        stock_transaction.lot,
                        stock_transaction.batch,
                        stock_transaction.expiry_date,
                        -stock_transaction.remaining_balance,
                        EXPIRY_REASON,
                        AUTOMATED_NOTES
                    )
                end

                stock_transactions
            end 

            private
            def expired_lots
                processed_lots = {}

                StockTransaction.where.not(expiry_date: nil)
                                .where('expiry_date <= ?', Time.zone.today.end_of_day)
                                .order(created_date: :desc)
                                .each_with_object([]) do |stock_transaction, lots|
                                    lot_key = [
                                      stock_transaction.stock_id,
                                      stock_transaction.lot,
                                      stock_transaction.batch,
                                      stock_transaction.expiry_date
                                    ]

                                    next if processed_lots[lot_key]

                                    processed_lots[lot_key] = true
                                    lots << stock_transaction if stock_transaction.remaining_balance.to_i.positive?
                                end
            end 
        end 
    end
end 