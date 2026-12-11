module Reports
  module Aggregate
    module Culture
      class GeneralCount
        def generate_report(month: nil, year: nil, lab_location_id: nil)
          process_data(query_record(month:, year:, lab_location_id:))
        end

        def process_data(records)
          data = expect_outcome
          records.each do |record|
            data["#{record[:result]}".to_sym] = {
              total: record[:total],
              associated_ids: UtilsService.insert_drilldown(record, 'Microbiology')
            }
          end
          data
        end

        def query_record(month: nil, year: nil, lab_location_id: nil)
          department = Department.find_by(name: 'Microbiology').id
          ActiveRecord::Base.connection.execute('SET SESSION group_concat_max_len = 1000000')
          Report.find_by_sql(
            "SELECT
              tr.value AS result,
              count(DISTINCT t.id) AS total,
              GROUP_CONCAT(DISTINCT t.id) AS associated_ids
            FROM
              tests t
                  INNER JOIN
              test_types tt ON tt.id = t.test_type_id AND tt.department_id = #{department}
                  INNER JOIN
              test_type_indicator_mappings ttim ON ttim.test_types_id = tt.id
                  INNER  JOIN
              test_indicators ti ON ti.id = ttim.test_indicators_id
                  INNER JOIN
              test_results tr ON tr.test_indicator_id = ti.id
                  AND tr.test_id = t.id
                  AND tr.voided = 0
                  where tt.id IN #{GlobalService.fetch_ids(TestType, ['Culture and Sensitivity'], %w[NLIMS_TT_0004_MWI])}
                  AND t.status_id IN #{Reports::TestStatusFilter.done_ids}
                  AND tr.value NOT IN ('0', '')
                  AND YEAR(t.created_date) =  #{year} AND month(t.created_date) = #{month}#{Reports::LabLocationFilter.condition(lab_location_id)}
                  GROUP BY result
          "
          )
        end

        def expect_outcome
          {
            "Growth": { total: 0, associated_ids: '' },
            "No growth": { total: 0, associated_ids: '' },
            "Mixed growth; no predominant organism": { total: 0, associated_ids: '' },
            "Growth of normal flora; no pathogens isolated": { total: 0, associated_ids: '' },
            "Growth of contaminants": { total: 0, associated_ids: '' }
          }
        end

        def report_utils
          Reports::Moh::ReportUtils
        end
      end
    end
  end
end
