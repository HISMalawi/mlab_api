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
        blood_packs = permitted[:blood_packs]
        test_details = permitted.slice(:method_of_testing, :machine_name_source).to_h.symbolize_keys
        unless permitted.key?(:test_id) && (permitted.key?(:test_indicators) || blood_packs.present?)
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
          # Adding blood packs to a verified cross-match never changes the verified test itself
          unless blood_packs.present? && Test.find(test_id).status == 'verified'
            results = Tests::TestResultsService.save_results(test_id:, indicators: indicators || [], remarks:,
                                                                **test_details)
          end
          # Extra blood packs (pints) entered on a cross-match become new cross-match tests on the same order
          Tests::BloodPackService.add_packs(Test.find(test_id), blood_packs)
        end
        # Once saved, so the machine name and method entered are suggested for the test type straight away
        Tests::EntrySuggestionsService.expire_for_test(test_id)
        render json: results
      rescue Tests::TestResultsService::UnknownIndicator => e
        render json: { message: e.message }, status: :bad_request
      rescue Tests::BloodPackService::NotAllowed => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      # Other blood packs (cross-match tests) on the order of the given cross-match test
      def blood_packs
        render json: Tests::BloodPackService.other_packs(Test.find(params.require(:test_id)))
      end

      # Machine names and methods of testing entered before for a test type
      def entry_suggestions
        render json: Tests::EntrySuggestionsService.for_test_type(params.require(:test_type_id))
      end

      # Authorises all completed blood packs on the order of the given cross-match test
      def authorize_blood_packs
        render json: Tests::BloodPackService.authorize_packs(Test.find(params.require(:test_id)), User.current)
      rescue Tests::BloodPackService::NotAllowed => e
        render json: { error: e.message }, status: :unprocessable_entity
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
        params.permit(:test_id, :remarks, :method_of_testing, :machine_name_source,
                      test_indicators: %i[indicator value machine_name save_as_option],
                      blood_packs: [{ test_indicators: %i[indicator value machine_name save_as_option] }])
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
