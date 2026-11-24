# frozen_string_literal: true

# stock management module
module StockManagement
  # stock service
  module StockService
    class << self
      def search_stock(item, page: 1, limit: 10)
        records = PaginationService.paginate(stock_list(search: item), page:, limit:)
        { data: records, meta: PaginationService.pagination_metadata(records) }
      end

      def stock_metadata(metadata)
        if metadata
          stock_items = Stock.joins(:stock_item)
                             .joins(:stock_transactions)
                             .group(
                               'stock_items.id',
                               'stocks.stock_location_id',
                               'stocks.id',
                               'stocks.minimum_order_level',
                               'stocks.quantity',
                               'stock_transactions.batch',
                               'stock_transactions.lot',
                               'stock_transactions.expiry_date'
                             )
                             .select(
                               'stock_items.*',
                               'stocks.stock_location_id',
                               'stocks.id as stock_id',
                               'stocks.minimum_order_level',
                               'stocks.quantity',
                               'stock_transactions.batch as batches',
                               'stock_transactions.lot as lots',
                               'stock_transactions.expiry_date as expiry_date'
                             )
          stock_items.each do |item|
            item.quantity = StockManagement::StockService.last_stock_transaction(
              item.stock_id,
              item.lots,
              item.batches,
              item.expiry_date
            )&.remaining_balance
          end
        else
          StockItem.left_joins(:stocks)
                   .select(
                     'stock_items.*',
                     'stocks.stock_location_id',
                     'stocks.minimum_order_level',
                     'stocks.quantity'
                   )
        end
      end

      def stock_item(stock_item)
        stock = Stock.find_by_stock_item_id(stock_item.id)
        transactions = StockTransaction.where(stock_id: stock.id).select('DISTINCT batch, lot')
        batches = transactions.pluck(:batch).compact.uniq
        lots = transactions.pluck(:lot).compact.uniq
        stock_item_json = stock_item.attributes.as_json
        stock_item_json.merge!({
                                 stock: stock,
                                 stock_unit: StockUnit.find(stock_item.measurement_unit).name,
                                 stock_category: StockCategory.find(stock_item.stock_category_id).name,
                                 stock_location: stock ? StockLocation.find(stock.stock_location_id).name : nil,
                                 batches: batches,
                                 lots: lots
                               })
        stock_item_json
      end

      def stock_list(search: nil, expired: false, sort_by: nil, sort_order: nil)
        relation = Stock.joins(:stock_item, :stock_location)
                        .select('stocks.*, stock_items.name as stock_item, stock_locations.name as stock_location')

        if search.present?
          term = "%#{search}%"
          relation = relation.where('stock_items.name LIKE ? OR stock_locations.name LIKE ?', term, term)
        end

        now_utc = Time.now.utc
        quoted_now = ActiveRecord::Base.connection.quote(now_utc)
        relation = relation.select(<<~SQL.squish)
          (
            SELECT MIN(lot_transactions.expiry_date)
            FROM stock_transactions lot_transactions
            WHERE lot_transactions.stock_id = stocks.id
              AND lot_transactions.voided = 0
              AND lot_transactions.remaining_balance > 0
              AND lot_transactions.expiry_date IS NOT NULL
          ) AS expiry_date,
          (
            SELECT lot_transactions.lot
            FROM stock_transactions lot_transactions
            WHERE lot_transactions.stock_id = stocks.id
              AND lot_transactions.voided = 0
              AND lot_transactions.remaining_balance > 0
              AND lot_transactions.expiry_date IS NOT NULL
            ORDER BY lot_transactions.expiry_date ASC, lot_transactions.id ASC
            LIMIT 1
          ) AS lot_number,
          EXISTS (
            SELECT 1 FROM stock_transactions expired_transactions
            WHERE expired_transactions.stock_id = stocks.id
              AND expired_transactions.voided = 0
              AND expired_transactions.remaining_balance > 0
              AND expired_transactions.expiry_date IS NOT NULL
              AND expired_transactions.expiry_date < #{quoted_now}
          ) AS expired_products
        SQL

        if expired
          relation = relation.where(<<~SQL.squish, now_utc)
            EXISTS (
              SELECT 1 FROM stock_transactions expired_transactions
              WHERE expired_transactions.stock_id = stocks.id
                AND expired_transactions.voided = 0
                AND expired_transactions.remaining_balance > 0
                AND expired_transactions.expiry_date IS NOT NULL
                AND expired_transactions.expiry_date < ?
            )
          SQL
        end

        sort_columns = {
          'expiration_date' => 'expiry_date',
          'expiry_date' => 'expiry_date',
          'lot_id' => 'lot_number',
          'lot_number' => 'lot_number',
          'product_name' => 'stock_items.name',
          'stock_item.name' => 'stock_items.name',
          'name' => 'stock_items.name'
        }
        if (sort_column = sort_columns[sort_by.to_s])
          direction = sort_order.to_s.downcase == 'desc' ? :desc : :asc
          relation = relation.order(sort_column => direction, 'stocks.id' => :asc)
        else
          relation = relation.order('stocks.id' => :asc)
        end

        relation
      end

      def voucher_number_already_used?(voucher_number)
        StockOrder.find_by(voucher_number:).present?
      end

      def create_stock_order(voucher_number, requisitions)
        ActiveRecord::Base.transaction do
          stock_order = StockOrder.create!(voucher_number:)
          requisitions.each do |requisition|
            StockRequisition.create!(
              stock_order_id: stock_order.id,
              stock_item_id: requisition[:stock_item_id],
              quantity_requested: requisition[:quantity_requested]
            )
          end
        end
      end

      def stock_transaction(stock_id, transaction_type, quantity, params)
        lot = params[:lot]
        batch = params[:batch]
        expiry_date = params[:expiry_date]
        receiving_from = if params[:receiving_from].nil? && positive_stock_adjustment_transaction_type?(transaction_type)
                           'Pharmacy'
                         else
                           params[:receiving_from]
                         end
        received_by = positive_stock_adjustment_transaction_type?(transaction_type) ? User.current.id : nil
        sending_to = params[:sending_to]
        optional_receiver = params[:optional_receiver]
        remarks = params[:remarks]
        balance = stock_transaction_calculate_remaining_balance(stock_id, lot, batch, expiry_date, quantity,
                                                                transaction_type)
        last_stock_transaction = last_stock_transaction(stock_id, lot, batch, expiry_date)
        overall_stock_balance_after_transaction = overall_stock_balance_after_transaction(last_stock_transaction,
                                                                                          quantity)
        overall_stock_balance_before_transaction = overall_stock_balance_before_transaction(last_stock_transaction)
        lot = last_stock_transaction&.lot.nil? ? lot : last_stock_transaction&.lot
        batch = last_stock_transaction&.batch.nil? ? batch : last_stock_transaction&.batch
        expiry_date = last_stock_transaction&.expiry_date.nil? ? expiry_date : last_stock_transaction&.expiry_date
        StockTransaction.create!(
          stock_id:,
          stock_transaction_type_id: StockTransactionType.find_by(name: transaction_type).id,
          lot:,
          quantity:,
          batch:,
          expiry_date:,
          receiving_from:,
          sending_to:,
          received_by:,
          optional_receiver:,
          remarks:,
          remaining_balance: balance,
          overall_stock_balance_after_transaction:,
          overall_stock_balance_before_transaction:
        )
      end

      def overall_stock_balance_after_transaction(last_stock_transaction, quantity)
        if last_stock_transaction.present?
          Stock.find(last_stock_transaction.stock_id).quantity + quantity.to_i
        else
          quantity.to_i
        end
      end

      def overall_stock_balance_before_transaction(last_stock_transaction)
        if last_stock_transaction.present?
          Stock.find(last_stock_transaction.stock_id).quantity
        else
          0
        end
      end

      def issue_stock_out(transaction_type, params)
        sending_to = params[:sending_to]
        stock_status_reason = params[:stock_status_reason]
        stock_items = params[:stock_items]
        return false if stock_items.blank?

        issued = false
        ActiveRecord::Base.transaction do
          stock_ids_by_item = Stock.where(stock_item_id: stock_items.map { |item| item[:stock_item_id] }.uniq)
                                   .order(:id).lock.to_a.index_by(&:stock_item_id)
          required_by_lot = Hash.new(0)
          stock_items.each do |stock_item|
            lot = stock_item[:lot]
            batch = stock_item[:batch]
            expiry_date = stock_item[:expiry_date]
            quantity_to_issue = stock_item[:quantity].to_s.to_i
            stock = stock_ids_by_item[stock_item[:stock_item_id].to_s.to_i]
            next unless stock && quantity_to_issue.positive?

            key = [stock.id, lot, batch, expiry_date]
            required_by_lot[key] += quantity_to_issue
          end

          valid_lines = stock_items.all? do |stock_item|
            stock = stock_ids_by_item[stock_item[:stock_item_id].to_s.to_i]
            stock && stock_item[:quantity].to_s.to_i.positive?
          end
          valid_balances = required_by_lot.all? do |(stock_id, lot, batch, expiry_date), quantity|
            stock_deduction_allowed?(stock_id, lot, batch, expiry_date, quantity)
          end
          raise ActiveRecord::Rollback unless valid_lines && valid_balances

          stock_movement = stock_movement_record(transaction_type, sending_to)
          stock_items.each do |stock_item|
            stock = stock_ids_by_item.fetch(stock_item[:stock_item_id].to_s.to_i)
            quantity_to_issue = stock_item[:quantity].to_s.to_i

            stock_item[:sending_to] = sending_to
            stock_transaction = stock_transaction(stock.id, transaction_type, -quantity_to_issue, stock_item)
            stock_movement_status(stock_transaction.id, 'Pending', stock_status_reason, stock_movement.id)
          end
          issued = true
        end
        issued
      end

      def approve_stock_movement(stock_movement_id)
        stock_movement_statuses = StockMovementStatus.where(stock_movement_id:)
        ActiveRecord::Base.transaction do
          stock_movement_statuses.each do |stock_movement_stat|
            next if stock_movement_already_approved?(stock_movement_stat.stock_transactions_id, stock_movement_id)

            stock_movement_status(stock_movement_stat.stock_transactions_id, 'Approved', nil, stock_movement_id)
            stock_transaction = StockTransaction.find(stock_movement_stat.stock_transactions_id)
            positive_stock_adjustment(Stock.find(stock_transaction.stock_id).stock_item_id, stock_transaction.quantity)
          end
        end
      end

      def reject_stock_movement(stock_movement_id, stock_status_reason, transaction_type)
        stock_movement_statuses = StockMovementStatus.where(
          stock_movement_id:,
          stock_status_id: StockStatus.find_by(name: 'Pending').id
        )
        ActiveRecord::Base.transaction do
          stock_movement_statuses.each do |stock_movement_stat|
            next if stock_movement_already_approved?(stock_movement_stat.stock_transactions_id, stock_movement_id)

            stock_transaction = reverse_stock_transaction(
              stock_movement_stat.stock_transactions_id,
              stock_status_reason,
              transaction_type
            )
            stock_movement_status(stock_transaction.id, 'Rejected', stock_status_reason, stock_movement_id)
          end
        end
      end

      def reverse_stock_transaction(stock_transaction_id, reason, transaction_type, quantity = nil, notes = nil)
        stock_transaction = StockTransaction.find(stock_transaction_id)
        quantity = quantity.present? ? quantity.to_i : stock_transaction.quantity
        overall_stock_balance_after_transaction = overall_stock_balance_after_transaction(stock_transaction, quantity)
        overall_stock_balance_before_transaction = overall_stock_balance_before_transaction(stock_transaction)
        StockTransaction.create!(
          stock_id: stock_transaction.stock_id,
          stock_transaction_type_id: StockTransactionType.find_by(name: transaction_type).id,
          lot: stock_transaction.lot,
          quantity:,
          batch: stock_transaction.batch,
          expiry_date: stock_transaction.expiry_date,
          receiving_from: stock_transaction.sending_to,
          sending_to: stock_transaction.receiving_from,
          received_by: stock_transaction.optional_receiver,
          optional_receiver: stock_transaction.received_by,
          remarks: notes,
          remaining_balance: stock_transaction.remaining_balance + quantity,
          reason:,
          overall_stock_balance_after_transaction:,
          overall_stock_balance_before_transaction:
        )
      end

      def stock_movement_already_approved?(stock_transactions_id, stock_movement_id)
        StockMovementStatus.where(
          stock_transactions_id:,
          stock_status_id: StockStatus.find_by(name: 'Approved').id,
          stock_movement_id:
        ).present?
      end

      def stock_movement_record(transaction_type, movement_to)
        StockMovement.create!(
          stock_transaction_type_id: StockTransactionType.find_by(name: transaction_type).id,
          movement_to:
        )
      end

      def stock_movement_status(stock_transactions_id, status, stock_status_reason, stock_movement_id)
        StockMovementStatus.find_or_create_by!(
          stock_transactions_id:,
          stock_status_id: StockStatus.find_by(name: status).id,
          stock_status_reason:,
          stock_movement_id:
        )
      end

      def stock_deduction_allowed?(stock_id, lot, batch, expiry_date, quantity)
        stock_transaction = last_stock_transaction(stock_id, lot, batch, expiry_date)
        stock_transaction.present? && stock_transaction.remaining_balance >= quantity.to_i
      end

      def last_stock_transaction(stock_id, lot, batch, expiry_date)
        stock_transaction = StockTransaction.where(stock_id:)
        stock_transaction = stock_transaction.where(lot:) if lot.present?
        stock_transaction = stock_transaction.where(batch:) if batch.present?
        stock_transaction = stock_transaction.where(expiry_date:) if expiry_date.present?
        stock_transaction.order(created_date: :desc).first
      end

      def positive_stock_adjustment_transaction_type?(transaction_type)
        ['In'].include?(transaction_type)
      end

      def stock_transaction_calculate_remaining_balance(stock_id, lot, batch, expiry_date, quantity, _transaction_type)
        stock_transaction = last_stock_transaction(stock_id, lot, batch, expiry_date)
        remaining_balance = stock_transaction&.remaining_balance.nil? ? 0 : stock_transaction&.remaining_balance
        quantity = quantity.to_i
        if stock_transaction.nil?
          quantity
        # elsif positive_stock_adjustment_transaction_type?(transaction_type)
        #   remaining_balance + quantity
        else
          remaining_balance + quantity
        end
      end

      def receive_stock_from_supplier_or_facility(params)
        ActiveRecord::Base.transaction do
          params[:stock_items].each do |stock_item|
            stock = Stock.find_by(stock_item_id: stock_item[:stock_item_id])
            stock_item[:receiving_from] = params[:receiving_from]
            stock_item[:sending_to] = params[:sending_to]
            stock_transaction(stock.id, 'In', stock_item[:quantity], stock_item)
            positive_stock_adjustment(stock.id, stock_item[:quantity])
          end
        end
      end

      # Should be called after requisition is approved
      def positive_stock_adjustment(stock_item_id, quantity)
        stock = Stock.find_by_stock_item_id(stock_item_id)
        return if stock.nil?

        stock.update!(quantity: stock.quantity + quantity.to_i)
      end

      # Should be called after stock is issued out/ expired / disposed
      def negative_stock_adjustment(stock, quantity)
        return if stock.nil?

        stock.update!(quantity: stock.quantity - quantity.to_i)
      end

      def dump_products(file_path)
        spreadsheet = ::Roo::Spreadsheet.open(file_path.to_s, { encoding: 'utf-8' })
        header = spreadsheet.row(1)

        (2..spreadsheet.last_row).each do |i|
          row = Hash[[header, spreadsheet.row(i)].transpose]
          create_or_skip_stock_item(row)
        rescue Encoding::InvalidByteSequenceError, Encoding::UndefinedConversionError => e
          Rails.logger.error("Encoding error in line #{i}: #{e.message}")
          raise "Invalid byte sequence in UTF-8 in line #{i}. Please check this line for special characters."
        end
      rescue Encoding::InvalidByteSequenceError, Encoding::UndefinedConversionError => e
        Rails.logger.error("Encoding error when opening file: #{e.message}")
        raise 'Invalid byte sequence in UTF-8 when opening file. The file may not be properly encoded in UTF-8.'
      end

      def create_or_skip_stock_item(row)
        ActiveRecord::Base.transaction do
          row.each do |key, value|
            if value.is_a?(String)
              row[key] = value.encode('UTF-8', 'UTF-8', invalid: :replace, undef: :replace, replace: '')
            end
          end

          existing_stock_item = StockItem.find_by(name: row['name'])

          if existing_stock_item
            Rails.logger.info "Stock item '#{existing_stock_item.name}' already exists. Skipping..."
            next
          end

          dispensable = row['dispensable'].to_s
          dispensable_unit = if dispensable.include?('dispensingUnit:')
                               dispensable.gsub('dispensingUnit:', '').strip
                             else
                               dispensable.strip
                             end

          stock_item = StockItem.create!(
            product_code: row['productCode'],
            name: row['name'],
            stock_category_id: StockCategory.find_or_create_by!(
              name: row['categoryDescription'] || row['category'],
              short_name: row['category']
            ).id,
            description: row['description'],
            measurement_unit: StockUnit.find_or_create_by!(name: dispensable_unit).id,
            quantity_unit: row['packSize'],
            strength: row['Strength']
          )

          stock_location_id = nil

          if row['Stock Location ID'].present?
            stock_location_id = row['Stock Location ID']
          elsif row['stock_location_id'].present?
            stock_location_id = row['stock_location_id']
          end

          if stock_location_id.nil? || !StockLocation.exists?(stock_location_id)
            default_location = StockLocation.find_or_create_by!(name: 'Main Store') do |location|
              location.description = 'Default stock location created during import'
            end
            stock_location_id = default_location.id
          end

          Stock.create!(
            stock_item_id: stock_item.id,
            stock_location_id: stock_location_id,
            quantity: 0,
            minimum_order_level: row['Minimum Order Level'] || 0
          )

          Rails.logger.info "Stock item '#{stock_item.name}' created successfully."
        end
      rescue StandardError => e
        Rails.logger.error "Error creating stock item: #{e.message}"
        Rails.logger.error "Problem row data: #{row.inspect}"

        if e.is_a?(ActiveRecord::RecordInvalid)
          invalid_record = e.record
          Rails.logger.error "Validation errors: #{invalid_record.errors.full_messages.join(', ')}"

          if invalid_record.errors.include?(:stock_location)
            Rails.logger.error "Stock location error. Available stock locations: #{StockLocation.pluck(:id, :name)}"
          end

          if invalid_record.errors.include?(:stock_category_id)
            Rails.logger.error "Stock category error. Available categories: #{StockCategory.pluck(:id, :name)}"
          end

          if invalid_record.errors.include?(:measurement_unit)
            Rails.logger.error "Measurement unit error. Available units: #{StockUnit.pluck(:id, :name)}"
          end
        end

        raise "#{e.message} (Row: #{row.inspect})"
      end
    end
  end
end
