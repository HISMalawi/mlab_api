# frozen_string_literal: true

module Reports
  # Restricts report queries to the tests of a single lab location.
  # A blank, "0" or "All" value means every lab location, so reports stay unfiltered by default.
  module LabLocationFilter
    ALL_LOCATIONS = %w[all 0 undefined null].freeze

    class << self
      # Returns the lab location id to filter by, or nil when every location is wanted.
      def normalize(value)
        return nil if value.blank? || ALL_LOCATIONS.include?(value.to_s.strip.downcase)

        Integer(value.to_s.strip, exception: false)
      end

      # SQL fragment for raw report queries, e.g. " AND t.lab_location_id = 2".
      def condition(lab_location_id, table_alias = 't')
        id = normalize(lab_location_id)
        id.nil? ? '' : " AND #{table_alias}.lab_location_id = #{id}"
      end

      # Applies the filter to an ActiveRecord relation whose table has a lab_location_id column.
      def apply(relation, lab_location_id)
        id = normalize(lab_location_id)
        id.nil? ? relation : relation.where(lab_location_id: id)
      end
    end
  end
end
