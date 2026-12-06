# frozen_string_literal: true

module Tests
  # Saves the results entered for a test: the previous result of every indicator is voided and the new value (if any)
  # stored. Saving a result moves the test to completed (see TestResult#set_test_status_to_completed).
  module TestResultsService
    # Raised when an indicator sent with the results does not exist
    class UnknownIndicator < StandardError; end

    # Where the machine name of a result came from: fetched from the machine or typed in
    MACHINE_NAME_SOURCES = %w[auto manual].freeze

    class << self
      # indicators: [{ indicator:, value:, machine_name:, save_as_option: }]
      # method_of_testing is only changed when given (a nil method_of_testing clears it)
      # machine_name_source: 'auto' or 'manual', stored with every result that has a machine name
      def save_results(test_id:, indicators:, remarks: nil, save_remarks: true, **options)
        ensure_indicators_exist!(indicators)
        Remark.find_or_create_by(tests_id: test_id).update(value: remarks) if save_remarks
        save_method_of_testing(test_id, options[:method_of_testing]) if options.key?(:method_of_testing)
        source = machine_name_source(options[:machine_name_source])
        indicators.collect do |indicator_obj|
          test_indicator_id = indicator_obj[:indicator]
          value = indicator_obj[:value]
          machine_name = indicator_obj[:machine_name]

          test_result = TestResult.find_by(test_id:, test_indicator_id:)
          test_result&.void('Edited')
          next if value.blank?

          value = value&.gsub('$', '')&.strip if value.present?
          save_value_as_option(test_id, test_indicator_id, value) if save_as_option?(indicator_obj[:save_as_option])
          TestResult.create!(test_id:, test_indicator_id:, value:, result_date: Time.now, machine_name:,
                             machine_name_source: machine_name.present? ? source : nil)
        end
      end

      private

      def save_method_of_testing(test_id, method_of_testing)
        Test.find(test_id).update!(method_of_testing: method_of_testing.to_s.strip.presence)
      end

      def machine_name_source(source)
        value = source.to_s.strip.downcase
        MACHINE_NAME_SOURCES.include?(value) ? value : nil
      end

      def ensure_indicators_exist!(indicators)
        indicators.each do |indicator_obj|
          test_indicator_id = indicator_obj[:indicator]
          next if TestIndicator.find_by_id(test_indicator_id).present?

          raise UnknownIndicator, "Indicator with id #{test_indicator_id} not does not exists"
        end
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
        # Some options carry stray spaces, so an option that only differs by them is not added again
        return if existing.exists?(['LOWER(TRIM(value)) = ?', value.downcase.strip])

        TestIndicatorRange.create!(test_indicator_id:, test_type_id:, value:, interpretation: value, sex: 'Both')
      end
    end
  end
end
