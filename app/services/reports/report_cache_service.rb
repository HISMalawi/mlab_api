# frozen_string_literal: true

# ReportCacheService module
module Reports
  # ReportCacheService module
  module ReportCacheService
    # Pass as lab_location_id to skip the lab location check
    ANY_LOCATION = :any

    class << self
      # A cached report built for another lab location is treated as a cache miss, so a stale report_id sent by the
      # client (e.g. after the lab location filter changed) never returns another location's figures.
      def find(id, lab_location_id: ANY_LOCATION)
        report = ReportCache.find_by(id:)
        return nil if report.nil?
        return nil unless same_location?(report.data, lab_location_id)

        serialize(report)
      end

      def create(data, lab_location_id: ANY_LOCATION)
        if data.is_a?(Hash) && lab_location_id != ANY_LOCATION
          data = data.merge(lab_location_id: Reports::LabLocationFilter.normalize(lab_location_id))
        end
        report = ReportCache.create(data:)
        serialize(report)
      end

      def serialize(report)
        return report.data.merge(report_id: report.id) unless report.data.is_a?(Array)

        report
      end

      private

      # Reports cached before lab location filtering existed cover every location (nil)
      def same_location?(data, lab_location_id)
        return true if lab_location_id == ANY_LOCATION || !data.is_a?(Hash)

        data['lab_location_id'] == Reports::LabLocationFilter.normalize(lab_location_id)
      end
    end
  end
end
