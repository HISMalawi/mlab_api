# frozen_string_literal: true

module Reports
  module Aggregate
    # Printed (collected) vs not printed (not collected) results, to show who orders tests but does not collect the
    # results. Rows are per ward, per lab department, per test (under its lab department) or per test and ward, and
    # can be limited to one lab department and/or one test.
    #
    # - Ordered: distinct tests whose current status is completed or verified.
    # - Collected: verified tests whose order was printed (A4 patient report or small label, recorded as a client
    #   order print trail) after the test's latest verification, i.e. a printout that carried the authorised result.
    # - Not collected: every other ordered test, i.e. completed tests (only authorised results can be printed) and
    #   verified tests whose order was not printed since they were verified.
    # So collected + not collected = ordered for every row.
    #
    # A test means every lab-specific version of it (e.g. Full Blood Count, FBC (Paeds) and FBC(CancerCenter)), which
    # share an NLIMS code; it is shown under the main version's name.
    class PrintedResults
      # The columns each grouping splits rows by, in display order
      GROUP_COLUMNS = {
        'ward' => %w[ward],
        'department' => %w[department],
        'test' => %w[department test],
        'test_ward' => %w[department test ward]
      }.freeze
      COLUMN_SQL = {
        'ward' => "COALESCE(fs.name, 'Unknown')",
        'department' => 'd.name',
        'test' => "COALESCE(NULLIF(tt.nlims_code, ''), CONCAT('id:', tt.id))"
      }.freeze
      COUNT_KEYS = %i[ordered collected not_collected].freeze
      # Names of the lab-specific versions of a test, e.g. "FBC (Paeds)", "ESR Peads", "FBC(CancerCenter)"
      VARIANT_PATTERN = /\(\s*(paed|cancer)|\bpea?ds\b/i

      def generate_report(from:, to:, group_by: 'ward', lab_location_id: nil, department_id: nil, test_type_id: nil)
        group_by = GROUP_COLUMNS.key?(group_by.to_s) ? group_by.to_s : 'ward'
        rows = query(from, to, group_by, lab_location_id, department_id.presence, test_family_ids(test_type_id))
        data = serialize(rows, group_by)
        {
          from:,
          to:,
          group_by:,
          department_id: department_id.presence&.to_s,
          test_type_id: test_type_id.presence&.to_s,
          data:,
          totals: COUNT_KEYS.to_h { |key| [key, data.sum { |row| row[key][:count] }] }
        }
      end

      private

      # rubocop:disable Metrics/MethodLength
      def query(from, to, group_by, lab_location_id, department_id, test_type_ids)
        completed, verified, issued = status_ids
        columns = GROUP_COLUMNS[group_by]
        ActiveRecord::Base.connection.execute('SET SESSION group_concat_max_len = 16777216')
        Report.find_by_sql(<<~SQL)
          SELECT
              #{columns.map { |column| "x.#{alias_for(column)}" }.join(', ')},
              COUNT(*) AS ordered,
              SUM(x.collected) AS collected,
              GROUP_CONCAT(x.test_id) AS ordered_ids,
              GROUP_CONCAT(CASE WHEN x.collected = 1 THEN x.test_id END) AS collected_ids,
              GROUP_CONCAT(CASE WHEN x.collected = 0 THEN x.test_id END) AS not_collected_ids
          FROM (
              SELECT
                  t.id AS test_id,
                  #{columns.map { |column| "#{COLUMN_SQL[column]} AS #{alias_for(column)}" }.join(', ')},
                  CASE
                    WHEN t.status_id IN (#{verified}, #{issued}) AND EXISTS (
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
                  AND t.status_id IN (#{completed}, #{verified}, #{issued})
                  AND t.created_date BETWEEN #{quote(from.to_date.beginning_of_day)} AND #{quote(to.to_date.end_of_day)}
                  #{"AND tt.department_id = #{department_id.to_i}" if department_id}
                  #{"AND t.test_type_id IN (#{test_type_ids.join(', ')})" if test_type_ids}
                  #{Reports::LabLocationFilter.condition(lab_location_id)}
          ) x
          GROUP BY #{columns.map { |column| "x.#{alias_for(column)}" }.join(', ')}
        SQL
      end
      # rubocop:enable Metrics/MethodLength

      # SQL column alias of a grouping column ("test" would clash with Kernel#test on the result rows)
      def alias_for(column)
        "group_#{column}"
      end

      def status_ids
        ids = Status.where(name: %w[completed verified issued]).pluck(:name, :id).to_h
        # An issued cross-match is a verified one whose blood was collected
        [ids.fetch('completed'), ids.fetch('verified'), ids.fetch('issued', ids.fetch('verified'))]
      end

      # The chosen test and its lab-specific versions (same NLIMS code), or nil for every test
      def test_family_ids(test_type_id)
        return nil if test_type_id.blank?

        test_type = TestType.unscoped.find_by(id: test_type_id)
        return [test_type_id.to_i] if test_type&.nlims_code.blank?

        TestType.unscoped.where(nlims_code: test_type.nlims_code).pluck(:id)
      end

      def serialize(rows, group_by)
        names = GROUP_COLUMNS[group_by].include?('test') ? test_names(rows.map { |row| row[alias_for('test')] }.uniq) : {}
        rows = rows.map { |row| build_row(row, group_by, names) }
        add_drilldowns(rows.sort_by { |row| sort_key(row, group_by) }, group_by)
      end

      # Ward and department reports: most not collected first. Test reports: under each lab department (and each
      # test, when split by ward), most not collected first.
      def sort_key(row, group_by)
        most_not_collected = -row[:not_collected][:count]
        case group_by
        when 'test' then [row[:department], most_not_collected, row[:test]]
        when 'test_ward' then [row[:department], row[:test], most_not_collected, row[:ward]]
        else [most_not_collected, row[:name].to_s]
        end
      end

      def build_row(row, group_by, names)
        columns = GROUP_COLUMNS[group_by].to_h do |column|
          value = row[alias_for(column)]
          [column.to_sym, column == 'test' ? names.fetch(value, value) : value]
        end
        ordered = row.ordered.to_i
        collected = row.collected.to_i
        {
          **columns,
          name: group_name(columns, group_by),
          ordered: { count: ordered, ids: row.ordered_ids },
          collected: { count: collected, ids: row.collected_ids },
          not_collected: { count: ordered - collected, ids: row.not_collected_ids },
          not_collected_percentage: ordered.zero? ? 0 : ((ordered - collected) * 100.0 / ordered).round(1)
        }
      end

      # The row's label, also used as the drilldown title
      def group_name(columns, group_by)
        case group_by
        when 'test' then columns[:test]
        when 'test_ward' then "#{columns[:test]} - #{columns[:ward]}"
        else columns[group_by.to_sym]
        end
      end

      # Every count carries a drilldown id listing its tests
      def add_drilldowns(rows, group_by)
        entries = rows.flat_map do |row|
          department = group_by == 'ward' ? 'All' : row[:department]
          COUNT_KEYS.map { |key| { entry_ids: { associated_ids: row[key][:ids].to_s }, department: } }
        end
        drilldowns = UtilsService.insert_drilldown_batch(entries)
        rows.each_with_index.map do |row, index|
          counts = COUNT_KEYS.each_with_index.to_h do |key, offset|
            [key, { count: row[key][:count], associated_ids: drilldowns[(index * 3) + offset] }]
          end
          row.merge(counts)
        end
      end

      # Display name of each test group: its main version (not a paediatric or cancer centre one), as the catalog
      # shows it (full or preferred name, per the test name display setting)
      def test_names(keys)
        ids = keys.select { |key| key.start_with?('id:') }.map { |key| key.delete_prefix('id:').to_i }
        types = TestType.unscoped.where(nlims_code: keys).or(TestType.unscoped.where(id: ids))
                        .select(:id, :name, :preferred_name, :nlims_code).to_a
        full_name = GlobalService.full_name_display?
        keys.index_with do |key|
          family = types.select { |type| key == "id:#{type.id}" || (type.nlims_code.present? && type.nlims_code == key) }
          main = family.min_by { |type| [type.name.to_s.match?(VARIANT_PATTERN) ? 1 : 0, type.id] }
          next key unless main

          full_name ? main.name : (main.preferred_name.presence || main.name)
        end
      end

      def quote(value)
        ActiveRecord::Base.connection.quote(value)
      end
    end
  end
end
