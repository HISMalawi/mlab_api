# frozen_string_literal: true

# API V1 module for MoH Report Controller
module Api
  module V1
    # Controller that handles all requests pertaining to MoH Reports
    class MohReportsController < ApplicationController
      before_action :report_params
      skip_before_action :report_params, only: %i[report_indicators]

      def report_indicators
        department = params.require(:department)
        render json: Reports::MohService.report_indicators(department)
      end

      def haematology
        data = find_cached_report(@report_id)
        data ||= cache_report(
          Reports::MohService.generate_haematology_report(@year, @lab_location_id)
        )
        render json: data
      end

      def blood_bank
        data = find_cached_report(@report_id)
        data ||= cache_report(
          Reports::MohService.generate_blood_bank_report(@year, @lab_location_id)
        )
        render json: data
      end

      def biochemistry
        data = find_cached_report(@report_id)
        data ||= cache_report(
          Reports::MohService.generate_biochemistry_report(@year, @lab_location_id)
        )
        render json: data
      end

      def parasitology
        data = find_cached_report(@report_id)
        data ||= cache_report(
          Reports::MohService.generate_parasitology_report(@year, @lab_location_id)
        )
        render json: data
      end

      def microbiology
        data = find_cached_report(@report_id)
        data ||= cache_report(
          Reports::MohService.generate_microbiology_report(@year, @lab_location_id)
        )
        render json: data
      end

      def serology
        data = find_cached_report(@report_id)
        data ||= cache_report(
          Reports::MohService.generate_serology_report(@year, @lab_location_id)
        )
        render json: data
      end

      def tb_report
        data = find_cached_report(@report_id)
        data ||= cache_report(
          Reports::MohService.generate_tb_report(@year, @lab_location_id)
        )
        render json: data
      end

      private

      # Cached reports are only reused for the lab location they were generated for
      def find_cached_report(report_id)
        Reports::ReportCacheService.find(report_id, lab_location_id: @lab_location_id)
      end

      def cache_report(data)
        Reports::ReportCacheService.create(data, lab_location_id: @lab_location_id)
      end

      def report_params
        @year = params.require(:year)
        @report_id = params[:report_id]
        @lab_location_id = Reports::LabLocationFilter.normalize(params[:lab_location_id])
      end
    end
  end
end
