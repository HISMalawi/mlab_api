# frozen_string_literal: true

module Reports
  module Aggregate
    # Printed (collected) vs not printed (not collected) results per ward or lab department, to show who orders tests
    # but does not collect the results.
    #
    # - Ordered: distinct tests whose current status is completed or verified.
    # - Collected: verified tests whose order was printed (A4 patient report or small label, recorded as a client
    #   order print trail) after the test's latest verification, i.e. a printout that carried the authorised result.
    # - Not collected: every other ordered test, i.e. completed tests (only authorised results can be printed) and
    #   verified tests whose order was not printed since they were verified.
    # So collected + not collected = ordered for every row.
    class PrintedResults
      GROUP_BY = {
        'ward' => "COALESCE(fs.name, 'Unknown')",
        'department' => 'd.name'
      }.freeze

      def generate_report(from:, to:, group_by: 'ward', lab_location_id: nil)
        group_by = GROUP_BY.key?(group_by.to_s) ? group_by.to_s : 'ward'
        rows = query(from, to, group_by, lab_location_id)
        data = serialize(rows, group_by)
        {
          from:,
          to:,
          group_by:,
          data:,
          totals: %i[ordered collected not_collected].to_h { |key| [key, data.sum { |row| row[key][:count] }] }
        }
      end

      private

      # rubocop:disable Metrics/MethodLength
      def query(from, to, group_by, lab_location_id)
        completed, verified = status_ids
        ActiveRecord::Base.connection.execute('SET SESSION group_concat_max_len = 16777216')
        Report.find_by_sql(<<~SQL)
          SELECT
              x.name,
              COUNT(*) AS ordered,
              SUM(x.collected) AS collected,
              GROUP_CONCAT(x.test_id) AS ordered_ids,
              GROUP_CONCAT(CASE WHEN x.collected = 1 THEN x.test_id END) AS collected_ids,
              GROUP_CONCAT(CASE WHEN x.collected = 0 THEN x.test_id END) AS not_collected_ids
          FROM (
              SELECT
                  t.id AS test_id,
                  #{GROUP_BY[group_by]} AS name,
                  CASE
                    WHEN t.status_id = #{verified} AND EXISTS (
                      SELECT 1 FROM client_order_print_trails p
                      WHERE p.order_id = t.order_id AND p.voided = 0
                        AND p.created_date >= (
                          SELECT MAX(ts.created_date) FROM test_statuses ts
                          WHERE ts.test_id = t.id AND ts.status_id = #{verified} AND ts.voided = 0
                        )
                    ) THEN 1
                    ELSE 0
                  END AS collected
              FROM tests t
                  INNER JOIN orders o ON o.id = t.order_id
                  INNER JOIN encounters e ON e.id = o.encounter_id
                  LEFT JOIN facility_sections fs ON fs.id = e.facility_section_id
                  INNER JOIN test_types tt ON tt.id = t.test_type_id
                  INNER JOIN departments d ON d.id = tt.department_id
              WHERE t.voided = 0
                  AND t.status_id IN (#{completed}, #{verified})
                  AND t.created_date BETWEEN #{quote(from.to_date.beginning_of_day)} AND #{quote(to.to_date.end_of_day)}
                  #{Reports::LabLocationFilter.condition(lab_location_id)}
          ) x
          GROUP BY x.name
        SQL
      end
      # rubocop:enable Metrics/MethodLength

      def status_ids
        ids = Status.where(name: %w[completed verified]).pluck(:name, :id).to_h
        [ids.fetch('completed'), ids.fetch('verified')]
      end

      # Most not collected first; every count carries a drilldown id listing its tests
      def serialize(rows, group_by)
        rows = rows.sort_by { |row| [-(row.ordered.to_i - row.collected.to_i), row.name.to_s] }
        drilldowns = drilldown_ids(rows, group_by)
        rows.each_with_index.map do |row, index|
          ordered = row.ordered.to_i
          collected = row.collected.to_i
          {
            name: row.name,
            ordered: { count: ordered, associated_ids: drilldowns[index * 3] },
            collected: { count: collected, associated_ids: drilldowns[(index * 3) + 1] },
            not_collected: { count: ordered - collected, associated_ids: drilldowns[(index * 3) + 2] },
            not_collected_percentage: ordered.zero? ? 0 : ((ordered - collected) * 100.0 / ordered).round(1)
          }
        end
      end

      def drilldown_ids(rows, group_by)
        department = group_by == 'department' ? nil : 'All'
        entries = rows.flat_map do |row|
          [row.ordered_ids, row.collected_ids, row.not_collected_ids].map do |ids|
            { entry_ids: { associated_ids: ids.to_s }, department: department || row.name }
          end
        end
        UtilsService.insert_drilldown_batch(entries)
      end

      def quote(value)
        ActiveRecord::Base.connection.quote(value)
      end
    end
  end
end
