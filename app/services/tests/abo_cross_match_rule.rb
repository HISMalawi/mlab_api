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

      def abo_type_ids
        TestType.unscoped.where(nlims_code: ABO_NLIMS_CODE).or(TestType.unscoped.where(name: ABO_NAME)).pluck(:id)
      end

      def cross_match_code?(nlims_code, name)
        nlims_code == CROSS_MATCH_NLIMS_CODE || name.to_s.casecmp?(CROSS_MATCH_NAME)
      end
    end
  end
end
