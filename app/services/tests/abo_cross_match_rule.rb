# frozen_string_literal: true

module Tests
  # Where a lab location has switched it on (LabLocationPreference::CROSS_MATCH_REQUIRES_ABO), results of a
  # cross-match can only be entered once the ABO And RhD Blood Grouping test of the same order has results.
  # - An order without an ABO test, or a lab without the setting, enters cross-match results as usual.
  # - Results already entered on a cross-match (completed or verified) can still be edited.
  # - An ABO test that will not be done (rejected, voided, not done) does not hold the cross-match back.
  # - Only results entered by staff are held back; results from analysers or NLIMS are not.
  # Tests are recognised by their national codes, so lab specific variants (e.g. "Cross-match(CancerCenter)") count.
  module AboCrossMatchRule
    ABO_NLIMS_CODE = 'NLIMS_TT_0029_MWI'
    CROSS_MATCH_NLIMS_CODE = 'NLIMS_TT_0030_MWI'
    ABO_NAME = 'ABO And RhD Blood Grouping'
    CROSS_MATCH_NAME = 'Cross-match'
    RESULTS_ENTERED = %w[completed verified].freeze
    WILL_NOT_BE_DONE = %w[test-rejected rejected voided not-done].freeze
    MESSAGE = 'Enter the ABO And RhD Blood Grouping results first'

    class << self
      # The ABO test this cross-match test is waiting for, or nil when its results can be entered
      def awaiting_abo(test)
        return nil if test.nil? || !cross_match_type?(test.test_type_id)

        awaiting_abo_for(order_id: test.order_id, lab_location_id: test.lab_location_id,
                         status: Status.find_by(id: test.status_id)&.name)
      end

      # Same as #awaiting_abo for a row of the tests list (values as returned by the tests query)
      def awaiting_abo_id(record)
        return nil unless cross_match_code?(record['test_type_nlims_code'], record['test_type'])

        awaiting_abo_for(order_id: record['order_id'], lab_location_id: record['lab_location_id'],
                         status: record['t_status'])&.id
      end

      # The blood group from the ABO test of the cross-match's order, shown on the cross-match result page:
      # { test_id:, status:, results: [{ name:, value: }] }, or nil when the order has no ABO results yet
      def abo_result_for(record)
        return nil unless cross_match_code?(record['test_type_nlims_code'], record['test_type'])

        abo_tests = Test.where(order_id: record['order_id'], test_type_id: abo_type_ids).order(id: :desc).to_a
        statuses = Status.where(id: abo_tests.map(&:status_id)).pluck(:id, :name).to_h
        abo = abo_tests.find { |test| RESULTS_ENTERED.include?(statuses[test.status_id]) }
        return nil if abo.nil?

        results = TestResult.where(test_id: abo.id).order(:id).index_by(&:test_indicator_id)
        { test_id: abo.id, status: statuses[abo.status_id],
          results: TestIndicator.where(id: results.keys).map { |indicator| { name: indicator.name, value: results[indicator.id].value } } }
      end

      # For an ABO test: the result of the order's other ABO test that already has results, so a different
      # grouping can be flagged when this one is entered. { test_id:, status:, value: } or nil.
      def previous_abo_result_for(record)
        return nil unless abo_code?(record['test_type_nlims_code'], record['test_type'])

        others = Test.where(order_id: record['order_id'], test_type_id: abo_type_ids).where.not(id: record['id'])
                     .order(id: :desc).to_a
        statuses = Status.where(id: others.map(&:status_id)).pluck(:id, :name).to_h
        other = others.find { |test| RESULTS_ENTERED.include?(statuses[test.status_id]) }
        return nil if other.nil?

        { test_id: other.id, status: statuses[other.status_id], value: grouping_value(other.id) }
      end

      # The patient's blood group as given by the ABO result of a cross-match's order
      def patient_group_value(abo_result)
        Array(abo_result&.dig(:results)).map { |result| result[:value] }.find { |value| BloodCompatibility.group_code(value) }
      end

      def cross_match_type?(test_type_id)
        type = TestType.unscoped.find_by(id: test_type_id)
        type.present? && cross_match_code?(type.nlims_code, type.name)
      end

      private

      def awaiting_abo_for(order_id:, lab_location_id:, status:)
        return nil if RESULTS_ENTERED.include?(status.to_s.downcase)
        return nil unless LabLocationPreference.enabled?(lab_location_id, LabLocationPreference::CROSS_MATCH_REQUIRES_ABO)

        abo_tests = Test.where(order_id:, test_type_id: abo_type_ids).order(:id).to_a
        return nil if abo_tests.empty?

        statuses = Status.where(id: abo_tests.map(&:status_id)).pluck(:id, :name).to_h
        return nil if abo_tests.any? { |abo| RESULTS_ENTERED.include?(statuses[abo.status_id]) }

        abo_tests.find { |abo| !WILL_NOT_BE_DONE.include?(statuses[abo.status_id]) }
      end

      def grouping_value(test_id)
        results = TestResult.where(test_id:).order(:id)
        grouping = TestIndicator.find_by(name: 'Grouping')
        (grouping && results.where(test_indicator_id: grouping.id).last || results.last)&.value
      end

      def abo_code?(nlims_code, name)
        nlims_code == ABO_NLIMS_CODE || name.to_s.casecmp?(ABO_NAME)
      end

      def abo_type_ids
        TestType.unscoped.where(nlims_code: ABO_NLIMS_CODE).or(TestType.unscoped.where(name: ABO_NAME)).pluck(:id)
      end

      def cross_match_code?(nlims_code, name)
        nlims_code == CROSS_MATCH_NLIMS_CODE || name.to_s.casecmp?(CROSS_MATCH_NAME)
      end
    end
  end
end
