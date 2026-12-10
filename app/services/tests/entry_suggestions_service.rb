# frozen_string_literal: true

module Tests
  # Machine names and methods of testing entered before for a test type, most recent first,
  # suggested when results of that test type are entered
  module EntrySuggestionsService
    LIMIT = 20
    # Only the latest tests of the test type are looked at, scanning all of them is too slow
    RECENT_TESTS = 2000
    # Looking them up can take a few seconds, while they rarely change
    CACHE_EXPIRY = 10.minutes

    class << self
      def for_test_type(test_type_id)
        Rails.cache.fetch(cache_key(test_type_id), expires_in: CACHE_EXPIRY) { lookup(test_type_id) }
      end

      # Results of the test were saved with a machine name or method: suggest them from the next lookup on
      def expire_for_test(test_id)
        test_type_id = Test.where(id: test_id).pick(:test_type_id)
        Rails.cache.delete(cache_key(test_type_id)) if test_type_id
      end

      private

      def cache_key(test_type_id)
        "tests/entry_suggestions/#{test_type_id.to_i}"
      end

      def lookup(test_type_id)
        test_ids = Test.where(test_type_id:).order(created_date: :desc).limit(RECENT_TESTS).pluck(:id)
        return { machine_names: [], methods: [] } if test_ids.empty?

        {
          machine_names: recent_values(TestResult.where(test_id: test_ids), 'test_results.machine_name',
                                       'test_results.created_date'),
          methods: recent_values(Test.where(id: test_ids), 'tests.method_of_testing', 'tests.created_date')
        }
      end

      def recent_values(scope, column, date_column)
        scope.where("TRIM(COALESCE(#{column}, '')) <> ''")
             .group(column)
             .order(Arel.sql("MAX(#{date_column}) DESC"))
             .limit(LIMIT)
             .pluck(Arel.sql(column))
             .map(&:strip)
             .uniq(&:downcase)
      end
    end
  end
end
