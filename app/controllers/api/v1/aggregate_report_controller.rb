# frozen_string_literal: true

# API V1 module for Aggregate Report Controller
module Api
  module V1
    # Controller that handles all requests pertaining to Aggregate Reports
    class AggregateReportController < ApplicationController
      def lab_statistics
        from, to, department, report_id = params.values_at(:from, :to, :department, :report_id)
        cached_data = find_cached_report(report_id)
        # Check if cached data matches the from/to dates
        data = if cached_report_matches?(cached_data, from, to)
                 cached_data
               else
                 cache_report(
                   Reports::Aggregate::LabStatistic.generate_report(from:, to:, department:, lab_location_id:)
                 )
               end
        render json: data
      end

      def drilldown
        associated_ids = params[:associated_ids]
        drilldown_service = Reports::DrilldownService.new(page: params[:page], limit: params[:per_page])
        render json: drilldown_service.drilldown(associated_ids)
      end

      def malaria_report
        today = Date.today.strftime('%Y-%m-%d')
        from, to, report_id = params.values_at(:from, :to, :report_id)
        to = to.present? ? to : today
        from = from.present? ? from : today
        cached_data = find_cached_report(report_id)
        data = if cached_report_matches?(cached_data, from, to)
                 cached_data
               else
                 cache_report(
                   Reports::Aggregate::Malaria.generate_report(from, to, lab_location_id)
                 )
               end
        render json: data
      end

      def user_statistics
        service = Reports::Aggregate::UserStatistic.new
        from, to, user, report_type, page, limit, report_id = user_stat_params
        user = %w[0 undefined].include?(user) ? nil : user
        data = nil
        unless report_type == 'summary'
          data ||= service.generate_report(from:, to:, user:, report_type:, page:, limit:, lab_location_id:)
        end
        data ||= find_cached_report(report_id)
        data ||= cache_report(
          service.generate_report(from:, to:, user:, report_type:, page:, limit:, lab_location_id:)
        )
        render json: { data: }
      end

      def infection
        from, to, department, report_id = params.values_at(:from, :to, :department, :report_id)
        service = Reports::Aggregate::Infection.new
        data = find_cached_report(report_id)
        data ||= cache_report(
          service.generate_report(from:, to:, department:, lab_location_id:)
        )
        render json: data
      end

      def turn_around_time
        from, to, department, unit = params.values_at(:from, :to, :department, :unit)
        service = Reports::Aggregate::TurnAroundTime.new
        data = find_cached_report(params[:report_id])
        data ||= cache_report(
          service.generate_report(from:, to:, unit:, department:, lab_location_id:)
        )
        render json: data
      end

      def rejected
        from, to, department, report_id = params.values_at(:from, :to, :department, :report_id)
        data = find_cached_report(report_id)
        data ||= cache_report(
          Reports::Aggregate::Rejected.generate_report(from:, to:, department:, lab_location_id:)
        )
        render json: data
      end

      def general_count
        month, year, report_id = params.values_at(:month, :year, :report_id)
        data = find_cached_report(report_id)
        data ||= cache_report(
          Reports::Aggregate::Culture::GeneralCount.new.generate_report(month:, year:, lab_location_id:)
        )
        render json: data
      end

      def wards_based_count
        month, year, report_id = params.values_at(:month, :year, :report_id)
        data = find_cached_report(report_id)
        data ||= cache_report(
          Reports::Aggregate::Culture::WardsBased.new.generate_report(month:, year:, lab_location_id:)
        )
        render json: data
      end

      def organisms_based_count
        month, year, report_id = params.values_at(:month, :year, :report_id)
        data = find_cached_report(report_id)
        data ||= cache_report(
          Reports::Aggregate::Culture::OrganismsBased.new.generate_report(month:, year:, lab_location_id:)
        )
        render json: data
      end

      def organisms_in_wards_count
        month, year, report_id = params.values_at(:month, :year, :report_id)
        data = find_cached_report(report_id)
        data ||= cache_report(
          Reports::Aggregate::Culture::OrganismsInWardCount.new.generate_report(month:, year:, lab_location_id:)
        )
        render json: data
      end

      def ast
        month, year, report_id = params.values_at(:month, :year, :report_id)
        data = find_cached_report(report_id)
        data ||= cache_report(
          Reports::Aggregate::Culture::Ast.new.generate_report(month:, year:, lab_location_id:)
        )
        render json: data
      end

      def department_report
        data = find_cached_report(params[:report_id])
        data ||= cache_report(
          department_report_service.generalize_depart_report
        )
        render json: data
      end

      def tb_tests
        service = Reports::Aggregate::TbTests.new
        data = find_cached_report(params[:report_id])
        data ||= cache_report(
          service.generate_report(from: params[:from], to: params[:to], lab_location_id:)
        )
        render json: data
      end

      # Printed (collected) vs not printed (not collected) results per ward, lab department, test or test and ward,
      # optionally for one lab department and/or one test ("All" or blank means every one)
      def printed_results
        from, to, group_by = params.require(%i[from to])
                                   .push(params[:group_by].presence || 'ward')
        filters = %i[department_id test_type_id].to_h do |key|
          value = params[key].to_s
          [key, value.blank? || value.casecmp?('all') || value == '0' ? nil : value]
        end
        data = find_cached_report(params[:report_id])
        data = nil unless data.is_a?(Hash) && data['from'] == from && data['to'] == to &&
                          data['group_by'] == group_by && filters.all? { |key, value| data[key.to_s] == value }
        data ||= cache_report(
          Reports::Aggregate::PrintedResults.new.generate_report(from:, to:, group_by:, lab_location_id:, **filters)
        )
        render json: data
      end

      private

      def department_report_service
        Reports::Aggregate::DepartmentReport.new(
          params.require(:from),
          params.require(:to),
          params.require(:department),
          lab_location_id
        )
      end

      # Cached reports are only reused for the lab location they were generated for
      def find_cached_report(report_id)
        Reports::ReportCacheService.find(report_id, lab_location_id: lab_location_id)
      end

      def cache_report(data)
        Reports::ReportCacheService.create(data, lab_location_id: lab_location_id)
      end

      # nil when the report covers every lab location
      def lab_location_id
        Reports::LabLocationFilter.normalize(params[:lab_location_id])
      end

      def cached_report_matches?(cached_data, from, to)
        cached_data.is_a?(Hash) && cached_data['from'] == from && cached_data['to'] == to &&
          cached_data['lab_location_id'] == lab_location_id
      end

      def user_stat_params
        params.values_at(:from, :to, :user, :report_type, :page, :limit, :report_id)
      end
    end
  end
end
