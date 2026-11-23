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
