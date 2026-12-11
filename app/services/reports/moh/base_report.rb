# frozen_string_literal: true

module Reports
  module Moh
    # Base class for MOH reports with shared functionality
    class BaseReport
      # nil means every lab location
      attr_accessor :lab_location_id
      # true rebuilds the report from the latest data even when a fresh saved copy exists
      attr_accessor :regenerate

      # Serves the saved report while it is fresh (see Report::FRESH_FOR), otherwise rebuilds it and updates the
      # saved copy. There is one saved report per report, year and lab location. The response carries
      # `generated_at` so users can see how current the figures are.
      def generate_report
        saved = saved_report
        return saved.data.merge('generated_at' => saved.updated_date) if reusable?(saved)

        data = build_report
        saved ||= Report.new(name: report_name(self.class::REPORT_NAME), year: year.to_s)
        saved.update!(data:, updated_date: Time.current)
        data.merge('generated_at' => saved.updated_date)
      end

      protected

      # Latest saved copy; older duplicates were left behind when saved reports used to expire after 20 hours
      def saved_report
        Report.where(name: report_name(self.class::REPORT_NAME), year: year.to_s)
              .order(updated_date: :desc, id: :desc)
              .first
      end

      def reusable?(saved)
        !regenerate && saved&.data.present? && saved.updated_date.present? &&
          saved.updated_date >= Report::FRESH_FOR.ago && report_complete?(saved.data)
      end

      # Restricts a query to the tests (under the given alias) of the selected lab location
      def location_condition(table_alias = 't')
        Reports::LabLocationFilter.condition(lab_location_id, table_alias)
      end

      # Restricts a date column to the report's year. A range can use an index on the column; YEAR(column) = year
      # cannot, so MySQL had to read every row to apply it.
      def year_range(column)
        report_year = Integer(year.to_s, 10)
        "(#{column} >= '#{report_year}-01-01' AND #{column} < '#{report_year + 1}-01-01')"
      end

      # The number in a result value, ignoring the flags around it: "7.9 -" and "-7.9" are 7.9. NULL for text
      # without a number, such as "NaN", which MySQL would otherwise read as 0 when comparing.
      # The match is cast to CHAR first: MySQL 8.4 drops the fraction when casting REGEXP_SUBSTR straight
      # to DECIMAL ("7.9" became 7.00).
      def numeric_value(column = 'tr.value')
        "CAST(CAST(REGEXP_SUBSTR(#{column}, '[0-9]+([.][0-9]+)?') AS CHAR(20)) AS DECIMAL(10, 2))"
      end

      # The year's cross-matches of patients with a haemoglobin result matching the comparison: from the same
      # year when hb_in_year, else from any date.
      # Starts from the year's cross-matches, a small set found by date, and checks each patient's Hb results,
      # rather than reading every Hb result ever recorded and walking to the patients' cross-matches.
      # NO_SEMIJOIN keeps MySQL from flattening the EXISTS into a join that starts from the Hb results again.
      def patients_transfused_by_hb(hb_comparison, indicator, hb_in_year:)
        ActiveRecord::Base.connection.execute('SET SESSION group_concat_max_len = 1000000')
        Report.find_by_sql <<~SQL
          SELECT
            MONTHNAME(ot.created_date) AS month,
            COUNT(DISTINCT ot.id) AS total,
            '#{indicator}' AS indicator,
            GROUP_CONCAT(DISTINCT ot.id) AS associated_ids
          FROM
              tests ot
                  INNER JOIN
              orders oo ON oo.id = ot.order_id
                  INNER JOIN
              encounters oe ON oe.id = oo.encounter_id
          WHERE
              ot.voided = 0#{location_condition('ot')}
                  AND ot.test_type_id IN #{GlobalService.fetch_ids(TestType, ['Cross-match'], %w[NLIMS_TT_0030_MWI])}
                  AND #{year_range('ot.created_date')}
                  AND ot.status_id IN #{Reports::TestStatusFilter.done_ids}
                  AND EXISTS (SELECT 1 FROM test_type_indicator_mappings ottim
                              WHERE ottim.test_types_id = ot.test_type_id
                                AND ottim.test_indicators_id IN #{GlobalService.fetch_ids(TestIndicator, ['Pack ABO Group'], %w[NLIMS_TI_0127_MWI])})
                  AND EXISTS (
                      SELECT /*+ NO_SEMIJOIN() */ 1
                      FROM
                          encounters e
                              INNER JOIN
                          orders o ON o.encounter_id = e.id
                              INNER JOIN
                          tests t ON t.order_id = o.id
                              INNER JOIN
                          test_results tr ON tr.test_id = t.id AND tr.voided = 0
                              INNER JOIN
                          test_type_indicator_mappings ttim ON ttim.test_types_id = t.test_type_id
                              AND ttim.test_indicators_id = tr.test_indicator_id
                      WHERE
                          e.client_id = oe.client_id
                              AND t.test_type_id IN #{GlobalService.fetch_ids(TestType, ['Haemoglobin', 'FBC', 'Full Blood Count'], %w[NLIMS_TT_0035_MWI NLIMS_TT_0105_MWI])}
                              AND tr.test_indicator_id IN #{GlobalService.fetch_ids(TestIndicator, ['Haemoglobin'], %w[NLIMS_TT_0105_MWI])}
                              AND t.status_id IN #{Reports::TestStatusFilter.done_ids}
                              AND t.voided = 0#{" AND #{year_range('t.created_date')}" if hb_in_year}
                              AND #{numeric_value} #{hb_comparison}
                              AND tr.value <> ''
                              AND tr.value IS NOT NULL)
          GROUP BY MONTHNAME(ot.created_date)
        SQL
      end

      # Saved reports are kept per lab location so that a location's figures never overwrite the facility totals
      def report_name(name)
        location_id = Reports::LabLocationFilter.normalize(lab_location_id)
        location_id.nil? ? name : "#{name}_location_#{location_id}"
      end

      # A saved report generated before an indicator was added to the report lacks that indicator, which breaks
      # the report page. Reports are only reused when they contain every current month and indicator; otherwise
      # they are stale and get regenerated.
      def report_complete?(data)
        @report.keys.all? do |month|
          data[month].is_a?(Hash) && @report_indicator.all? { |indicator| data[month].key?(indicator) }
        end
      end

      def update_report_counts_optimized(counts, department)
        # Collect all drilldown data to create in batch
        drilldown_records = []

        counts.each do |count|
          month_name = count.month.downcase
          # Only process the specific indicator for this count, not all indicators
          @report[month_name][count.indicator.to_sym] = {
            count: count.total,
            associated_ids: count.associated_ids # Store the raw associated_ids temporarily
          }

          # Collect drilldown data for batch creation
          drilldown_records << {
            data: { associated_ids: count.associated_ids, department: department }
          }
        end

        # Create all drilldown identifiers in batch
        created_drilldowns = create_drilldown_identifiers_batch(drilldown_records)

        # Update the report with the created drilldown IDs
        drilldown_index = 0
        counts.each do |count|
          month_name = count.month.downcase
          @report[month_name][count.indicator.to_sym][:associated_ids] = created_drilldowns[drilldown_index]
          drilldown_index += 1
        end

        @report
      end

      def create_drilldown_identifiers_batch(drilldown_records)
        return [] if drilldown_records.empty?

        # Add timestamps and other required fields
        timestamp = Time.current
        user_id = User.current&.id || 1

        # Pre-generate UUIDs so we can return them
        uuids = drilldown_records.map { SecureRandom.uuid }

        records_to_insert = drilldown_records.map.with_index do |record, index|
          {
            id: uuids[index],
            data: record[:data].to_json,
            voided: 0,
            creator: user_id,
            created_date: timestamp,
            updated_date: timestamp
          }
        end

        # Bulk insert without returning (MySQL compatible)
        DrilldownIdentifier.insert_all(records_to_insert)

        # Return the pre-generated UUIDs
        uuids
      end
    end
  end
end
