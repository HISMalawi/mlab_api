# frozen_string_literal: true

# module Api
module Api
  # module V1
  module V1
    # stock report controller
    class StockReportsController < ApplicationController
      def stock_movement_report
        from = params[:from]
        to = params[:to]
        transaction_type = params[:transaction_type]
        page = params[:page]
        limit = params[:per_page]
        stock_movements = StockManagement::Report::StockMovementService.stock_movements(
          from, to, transaction_type
        )
        render json: stock_movements
      end

      def lot_reconciliation_report
        from = Date.iso8601(params.require(:from))
        to = Date.iso8601(params.require(:to))

        if from > to
          return render json: { error: 'Start date must be before or equal to end date.' }, status: :unprocessable_entity
        end

        report = StockManagement::Report::LotReconciliationService.lot_reconciliation(from, to)
        render json: { from:, to:, data: report }
      rescue Date::Error, ActionController::ParameterMissing
        render json: { error: 'A valid start date and end date are required.' }, status: :unprocessable_entity
      end
    end
  end
end
