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
        render_report(:generate_haematology_report)
      end

      def blood_bank
        render_report(:generate_blood_bank_report)
      end

      def biochemistry
        render_report(:generate_biochemistry_report)
      end

      def parasitology
        render_report(:generate_parasitology_report)
      end

      def microbiology
        render_report(:generate_microbiology_report)
      end

      def serology
        render_report(:generate_serology_report)
      end

      def tb_report
        render_report(:generate_tb_report)
      end

      private

      # regenerate=true rebuilds the report from the latest data instead of serving a saved or cached copy
      def render_report(generator)
        data = find_cached_report(@report_id) unless @regenerate
        data ||= cache_report(
          Reports::MohService.public_send(generator, @year, @lab_location_id, regenerate: @regenerate)
        )
        render json: data
      end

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
        @regenerate = ActiveModel::Type::Boolean.new.cast(params[:regenerate]) || false
      end
    end
  end
end
