# frozen_string_literal: true

module Tests
  # Several blood packs (pints) can be cross-matched for one patient. Each pack is its own Cross-match test on the
  # patient's order, so packs are counted in reports like any other test. The result page of a cross-match lets
  # users add packs: every added pack becomes a copy of the cross-match test it was entered from (same order,
  # specimen and lab location), brought to the same status as that test, with its own results. Everything is
  # recorded as done by the logged in user.
  module BloodPackService
    CROSS_MATCH_NLIMS_CODE = 'NLIMS_TT_0030_MWI'
    # Statuses copied from the cross-match test to the added packs, in workflow order ("pending" is given to every
    # new test on creation and "completed" by saving its results). Added packs are never copied as verified: they
    # are authorised like any other test (see #authorize_packs).
    COPIED_STATUSES = %w[started completed].freeze
    # Packs can be added while the cross-match is in progress or once it is verified (rejected, voided or not done
    # cross-matches cannot get packs)
    ALLOWED_STATUSES = %w[pending started completed verified issued].freeze

    # Raised when packs cannot be added to the test
    class NotAllowed < StandardError; end

    class << self
      def cross_match?(test)
        test.test_type&.nlims_code == CROSS_MATCH_NLIMS_CODE || test.test_type&.name.to_s.casecmp?('cross-match')
      end

      # packs: [{ test_indicators: [{ indicator:, value:, machine_name:, save_as_option: }] }]
      # Returns the tests created for the packs.
      def add_packs(test, packs)
        return [] if packs.blank?

        ensure_allowed!(test)
        packs.map do |pack|
          pack_test = create_pack_test(test)
          copy_statuses(test, pack_test)
          Tests::TestResultsService.save_results(test_id: pack_test.id, indicators: pack[:test_indicators] || [],
                                                 save_remarks: false)
          pack_test
        end
      end

      # Authorises every completed blood pack (cross-match test) of the test's order, the test included. Like a
      # single authorisation, a pack cannot be authorised by the user who completed it; those are skipped.
      def authorize_packs(test, user)
        raise NotAllowed, 'Only blood packs of a cross-match can be authorised together' unless cross_match?(test)

        verified = Status.find_by!(name: 'verified')
        authorized = []
        skipped = []
        ActiveRecord::Base.transaction do
          order_packs(test).select { |pack| pack.status == 'completed' }.each do |pack|
            if completed_by_id(pack) == user.id
              skipped << { id: pack.id, reason: 'completed by you' }
              next
            end
            TestCatalog::TestStatusesService.update_test_status(TestStatus.find_by!(test_id: pack.id), verified)
            authorized << pack.id
          end
        end
        { authorized:, skipped: }
      end

      # The other blood packs (cross-match tests) of the test's order, oldest first
      def other_packs(test)
        return [] unless cross_match?(test)

        order_packs(test).reject { |pack| pack.id == test.id }.map { |pack| serialize_pack(pack) }
      end

      private

      def order_packs(test)
        Test.where(order_id: test.order_id, test_type_id: test.test_type_id).order(:id).to_a
      end

      # User who completed the test, as shown on the result page ("Performed By")
      def completed_by_id(pack)
        TestStatus.where(test_id: pack.id, status_id: Status.find_by(name: 'completed')&.id).order(:id).first&.creator
      end

      def ensure_allowed!(test)
        raise NotAllowed, 'Blood packs can only be added to a cross-match test' unless cross_match?(test)
        return if ALLOWED_STATUSES.include?(test.status)

        raise NotAllowed, "Blood packs cannot be added to a cross-match that is #{test.status}"
      end

      # Same as adding a test to the order manually, including staging it for NLIMS
      def create_pack_test(test)
        pack_test = Test.create!(
          specimen_id: test.specimen_id, order_id: test.order_id, test_type_id: test.test_type_id,
          test_panel_id: test.test_panel_id, lab_location_id: test.lab_location_id,
          method_of_testing: test.method_of_testing
        )
        UnsyncOrder.create!(test_or_order_id: pack_test.id, data_not_synced: 'add_test_to_order', data_level: 'test',
                            sync_status: false, created_date: Time.now, updated_date: Time.now)
        pack_test
      end

      def copy_statuses(test, pack_test)
        reached = TestStatus.where(test_id: test.id).order(:id).map { |status| status.status&.name }
        Status.where(name: COPIED_STATUSES & reached).sort_by { |status| COPIED_STATUSES.index(status.name) }
              .each do |status|
          TestStatus.create!(test_id: pack_test.id, status_id: status.id)
          pack_test.update!(status_id: status.id)
        end
      end

      def serialize_pack(pack)
        indicator_ids = TestTypeTestIndicator.where(test_types_id: pack.test_type_id).order(:id).pluck(:test_indicators_id)
        results = TestResult.where(test_id: pack.id, test_indicator_id: indicator_ids).order(:id)
                            .index_by(&:test_indicator_id)
        {
          id: pack.id,
          status: pack.status,
          completed_by_id: completed_by_id(pack),
          created_date: pack.created_date,
          results: TestIndicator.where(id: indicator_ids).sort_by { |i| indicator_ids.index(i.id) }.map do |indicator|
            { indicator_id: indicator.id, name: indicator.name, value: results[indicator.id]&.value }
          end
        }
      end
    end
  end
end
