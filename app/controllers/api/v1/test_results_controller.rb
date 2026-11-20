# frozen_string_literal: true

# Api controller module
module Api
  # V1 API module
  module V1
    # Test Results controller module to handle saving of results
    class TestResultsController < ApplicationController
      def index
        render json: TestResult.all
      end

      def show
        render json: TestResult.find(params[:id])
      end

      def create
        permitted = test_result_params
        test_id = permitted[:test_id]
        indicators = permitted[:test_indicators]
        remarks = permitted[:remarks]
        unless permitted.key?(:test_id) && permitted.key?(:test_indicators)
          render json: { message: MessageService::MISSING_REQUIRED_PARAMETERS }, status: :bad_request and return
        end

        # Where the lab requires it, a cross-match waits for the ABO results of its order
        awaiting_abo = Tests::AboCrossMatchRule.awaiting_abo(Test.find_by(id: test_id))
        if awaiting_abo
          render json: { error: Tests::AboCrossMatchRule::MESSAGE, abo_test_id: awaiting_abo.id },
                 status: :unprocessable_entity and return
        end

        results = []
        ActiveRecord::Base.transaction do
          Remark.find_or_create_by(tests_id: test_id).update(value: remarks)
          results = indicators.collect do |indicator_obj|
            test_indicator_id = indicator_obj[:indicator]
            value = indicator_obj[:value]
            machine_name = indicator_obj[:machine_name]
            unless TestIndicator.find_by_id(test_indicator_id).present?
              render json: { message: "Indicator with id #{test_indicator_id} not does not exists" },
                     status: :bad_request and return
            end

            # Handle cross match results with same pack number
            # void_previous_x_matches(test_indicator_id, value) if Test.find(test_id).test_type_id == 30
            test_result = TestResult.find_by(test_id:, test_indicator_id:)
            test_result&.void('Edited')
            next if value.blank?

            value = value&.gsub('$', '')&.strip if value.present?
            save_value_as_option(test_id, test_indicator_id, value) if save_as_option?(indicator_obj[:save_as_option])
            TestResult.create!(test_id:, test_indicator_id:, value:,
                               result_date: Time.now, machine_name:)
          end
        end
        render json: results
      end

      def update
        @test_result.update!(test_result_params)
        render json: @test_result
      end

      def destroy
        @test_result.void(params[:retired_reason])
        render json: { message: MessageService::RECORD_DELETED }
      end

      private

      def test_result_params
        params.permit(:test_id, :remarks, test_indicators: %i[indicator value machine_name save_as_option])
      end

      def save_as_option?(flag)
        ActiveModel::Type::Boolean.new.cast(flag) == true
      end

      # Stores a manually entered ("Other") result as a selectable option of a
      # dropdown measure for the test's test type, so it is offered next time.
      def save_value_as_option(test_id, test_indicator_id, value)
        return if value.blank?

        test_type_id = Test.find(test_id).test_type_id
        mapping = TestTypeTestIndicator.find_by(test_types_id: test_type_id, test_indicators_id: test_indicator_id)
        return unless %w[auto_complete alpha_numeric].include?(mapping&.test_indicator_type)

        existing = TestIndicatorRange.where(test_indicator_id:, test_type_id:, retired: 0)
        return if existing.exists?(['LOWER(value) = ?', value.downcase])

        TestIndicatorRange.create!(test_indicator_id:, test_type_id:, value:, interpretation: value, sex: 'Both')
      end

      def void_previous_x_matches(test_indicator_id, value)
        return if value.blank? || test_indicator_id != 126

        test_ids = TestResult.where(test_indicator_id:, value:).order(created_date: :desc).limit(100).pluck('test_id')
        test_results = TestResult.where(test_id: test_ids)
        test_results.each do |result|
          result.void("Voided due to having same pack number result as #{test_ids}")
        end
      end
    end
  end
end
