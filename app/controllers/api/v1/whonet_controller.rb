# frozen_string_literal: true

# API V1 module for whonet Report Controller
module Api
  module V1
    # Controller that handles all requests pertaining to whonet Reports
    class WhonetController < ApplicationController
      def whonet_report
        data = whonet_service.process_data
        render json: data
      end

      def whonet_report_csv
        csv = whonet_service.generate_csv
        send_data csv, filename: "whonet_report_#{params.require(:start_date)}_to_#{params.require(:end_date)}.csv"
      end

      private

      def whonet_service
        WhonetService::WhoNet.new(params.require(:start_date), params.require(:end_date), params[:lab_location_id])
      end
    end
  end
end
