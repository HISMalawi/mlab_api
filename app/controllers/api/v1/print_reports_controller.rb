# frozen_string_literal: true

# API V1 module for Aggregate Report Controller
module Api
  module V1
    # Controller that handles all requests pertaining to printing Reports
    class PrintReportsController < ActionController::Base
      def index
        from, to, order_ids, encounter_id = params.values_at(:from, :to, :order_ids, :encounter_id)
        order_id = JSON.parse(order_ids)[0]
        test_service = Tests::TestService.new
        @test_service = test_service.client_report(params[:client_id], from, to, order_id, encounter_id)
        @test_service = {
          data: @test_service,
          facility: GlobalService.current_location,
          use_full_name: GlobalService.full_name_display?
        }
        # thermal: the 80mm receipt layout printed on thermal printers, from the same data and logic as A4
        @layout = params[:layout] == 'thermal' ? 'thermal' : 'a4'
      end

      def stock_order
        @stock_order = StockOrder.find(params[:id])
      end
    end
  end
end
