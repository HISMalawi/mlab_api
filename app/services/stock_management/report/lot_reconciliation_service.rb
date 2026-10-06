# frozen_string_literal: true

module StockManagement
  module Report
    module LotReconciliationService
      class << self
        def lot_reconciliation(from, to)
          query = Stock.sanitize_sql_array([<<~SQL, { from:, to: }])
            SELECT
              si.product_code,
              si.name AS product_name,
              transactions.lot,
              transactions.batch,
              MAX(transactions.expiry_date) AS expiry_date,
              sl.name AS stock_location,
              SUM(CASE WHEN transactions.quantity > 0 AND stt.name <> 'Adjust Stock' THEN transactions.quantity ELSE 0 END) AS qty_received,
              ABS(SUM(CASE WHEN transactions.quantity < 0 AND stt.name <> 'Adjust Stock' THEN transactions.quantity ELSE 0 END)) AS qty_issued,
              SUM(CASE WHEN stt.name = 'Adjust Stock' AND transactions.quantity > 0 THEN transactions.quantity ELSE 0 END) AS adjustments_positive,
              ABS(SUM(CASE WHEN stt.name = 'Adjust Stock' AND transactions.quantity < 0 THEN transactions.quantity ELSE 0 END)) AS adjustments_negative,
              GROUP_CONCAT(DISTINCT CASE WHEN stt.name = 'Adjust Stock' THEN transactions.reason END ORDER BY transactions.reason SEPARATOR ', ') AS adjustment_reasons,
              COALESCE((
                SELECT current_transaction.remaining_balance
                FROM stock_transactions current_transaction
                WHERE current_transaction.stock_id = transactions.stock_id
                  AND current_transaction.lot <=> transactions.lot
                  AND current_transaction.batch <=> transactions.batch
                  AND current_transaction.voided = 0
                ORDER BY current_transaction.created_date DESC, current_transaction.id DESC
                LIMIT 1
              ), 0) AS stock_on_hand
            FROM stock_transactions transactions
            INNER JOIN stocks s ON s.id = transactions.stock_id
            INNER JOIN stock_items si ON si.id = s.stock_item_id AND si.voided = 0
            INNER JOIN stock_transaction_types stt ON stt.id = transactions.stock_transaction_type_id AND stt.voided = 0
            LEFT JOIN stock_locations sl ON sl.id = s.stock_location_id AND sl.voided = 0
            WHERE transactions.voided = 0
              AND DATE(transactions.created_date) BETWEEN :from AND :to
            GROUP BY s.id, si.product_code, si.name, transactions.lot, transactions.batch, sl.name
            ORDER BY si.product_code, transactions.lot, transactions.batch
          SQL

          Stock.find_by_sql(query).map(&:attributes)
        end
      end
    end
  end
end