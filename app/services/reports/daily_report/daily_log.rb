# frozen_string_literal: true

# Module Reports
module Reports
  # Daily reports module
  module DailyReport
    # Module service for generating daily log reports
    module DailyLog
      # Enough room for every "[indicator, result]" pair of a test
      RESULTS_MAX_LEN = 16_777_216

      class << self
        def generate_report(report_type, options = {})
          case report_type
          when 'test_record'
            collection = query(options[:from], options[:to], options[:test_status], options[:department],
                               options[:test_type], options[:min_age], options[:max_age], options[:wards],
                               options[:lab_location_id])
            test_record(options[:from], options[:to], options[:test_status], options[:department], options[:test_type],
                        collection)
          when 'patient_record'
            collection = query(options[:from], options[:to], options[:test_status], options[:department],
                               options[:test_type], options[:min_age], options[:max_age], options[:wards],
                               options[:lab_location_id])
            patient_record(options[:from], options[:to], collection)
          else
            []
          end
        end

        # Returns one row per test (ordered by test id) with its indicator results packed in `results_json`, a JSON
        # array of [indicator name, result] pairs in test type indicator order.
        #
        # Joining test statuses, order statuses and test results directly multiplied every test into
        # indicators x statuses x order statuses rows (e.g. ~144 rows per FBC test) that were then collapsed again in
        # Ruby. The per-test values picked from those rows are computed here directly instead:
        # - the test status is the earliest one matching the status filter,
        # - the order status (receipt date, person talked to, rejection reason) is the order's earliest one,
        # - result_date comes from the first indicator's first result.
        # rubocop:disable Metrics/MethodLength
        def query(from, to, test_status, department, test_type, min_age=nil, max_age=nil, wards=nil,
                  lab_location_id=nil)
          from = from.present? ? from : Date.today
          to = to.present? ? to : Date.today
          test_status_ids = if test_status.present?
                              report_utils.status_ids(test_status)
                            else
                              report_utils.status_ids(%w[
                                                        completed verified
                                                      ])
                            end
          test_status_condition = test_status.present? && test_status.downcase == "'all'" ? ' ' : "AND ts.status_id IN #{test_status_ids}"
          depart_condition = department.present? ? " AND d.name = '#{department}' " : ' '
          test_type_condition = test_type.present? ? " AND tt.id = '#{test_type}' " : ' '
          age_condition = max_age.present? ? " AND p.date_of_birth >= '#{max_age}' AND p.date_of_birth <= '#{min_age}'" : ' '
          facility_condition = wards.present? ? " AND e.facility_section_id IN #{wards}" : ' '
          ActiveRecord::Base.connection.execute("SET SESSION group_concat_max_len = #{RESULTS_MAX_LEN}")
          Report.find_by_sql("
            SELECT
                x.*,
                (
                  SELECT tr1.result_date
                  FROM test_type_indicator_mappings ttim1
                      JOIN test_indicators ti1 ON ti1.id = ttim1.test_indicators_id
                      LEFT JOIN test_results tr1 ON tr1.test_id = x.test_id
                        AND tr1.test_indicator_id = ti1.id AND tr1.voided = 0
                  WHERE ttim1.test_types_id = x.test_type_id
                  ORDER BY ttim1.id, tr1.id
                  LIMIT 1
                ) AS result_date,
                (
                  SELECT ts.created_date FROM test_statuses ts
                  WHERE ts.test_id = x.test_id #{test_status_condition}
                  ORDER BY ts.id
                  LIMIT 1
                ) AS test_status_created_date,
                os.created_date AS order_status_created_date,
                os.person_talked_to AS status_person_talked_to,
                sr.description AS status_rejection_reason
            FROM (
                SELECT
                    t.id AS test_id,
                    ANY_VALUE(t.test_type_id) AS test_type_id,
                    ANY_VALUE(o.id) AS order_id,
                    ANY_VALUE(t.created_date) AS test_created_date,
                    ANY_VALUE(c.id) AS patient_no,
                    ANY_VALUE(e.id) AS visit_no,
                    ANY_VALUE(CONCAT(p.first_name, ' ', p.last_name)) AS patient_name,
                    ANY_VALUE(p.date_of_birth) AS dob,
                    ANY_VALUE(fs.name) AS ward,
                    ANY_VALUE(o.accession_number) AS accession_number,
                    ANY_VALUE(s.name) AS specimen,
                    ANY_VALUE(tt.name) AS test_type,
                    ANY_VALUE(d.name) AS department,
                    CONCAT('[', GROUP_CONCAT(JSON_ARRAY(ti.name, tr.value) ORDER BY ttim.id, tr.id SEPARATOR ','), ']')
                      AS results_json,
                    ANY_VALUE(t.status_id) AS test_status_id,
                    ANY_VALUE(o.status_id) AS order_status_id,
                    ANY_VALUE(p.sex) AS gender
                FROM
                    tests t
                        JOIN
                    orders o ON o.id = t.order_id
                        JOIN
                    encounters e ON e.id = o.encounter_id
                        JOIN
                    facility_sections fs ON fs.id = e.facility_section_id
                        JOIN
                    clients c ON c.id = e.client_id
                        JOIN
                    people p ON p.id = c.person_id
                        JOIN
                    specimen s ON s.id = t.specimen_id
                        JOIN
                    test_types tt ON tt.id = t.test_type_id
                        JOIN
                    test_type_indicator_mappings ttim ON ttim.test_types_id = tt.id
                        JOIN
                    test_indicators ti ON ti.id = ttim.test_indicators_id
                        JOIN
                    departments d ON d.id = tt.department_id
                        LEFT JOIN
                    test_results tr ON tr.test_id = t.id
                        AND tr.test_indicator_id = ti.id AND tr.voided = 0
                WHERE t.created_date BETWEEN '#{from.to_date.beginning_of_day}' AND '#{to.to_date.end_of_day}'
                    AND EXISTS (SELECT 1 FROM test_statuses ts WHERE ts.test_id = t.id #{test_status_condition})
                    #{depart_condition}
                    #{test_type_condition}
                    #{age_condition}
                    #{facility_condition}
                    #{Reports::LabLocationFilter.condition(lab_location_id)}
                GROUP BY t.id
            ) x
                LEFT JOIN
            order_statuses os ON os.id = (
              SELECT MIN(os1.id) FROM order_statuses os1 WHERE os1.order_id = x.order_id
            )
                LEFT JOIN
            status_reasons sr ON os.status_reason_id = sr.id
            ORDER BY x.test_id
          ")
        end
        # rubocop:enable Metrics/MethodLength

        def test_record(from, to, _test_status, department, test_type, collection)
          data = serialize_test_record(collection)
          {
            from:,
            to:,
            completed_tests: data.length,
            department:,
            test_type: TestType.find_by(id: test_type)&.name,
            data:
          }
        end

        def patient_record(from, to, collection)
          data = serialize_patient_record(collection)
          {
            from:,
            to:,
            visits: data.uniq,
            data:
          }
        end

        # rubocop:disable Metrics/MethodLength, Metrics/AbcSize
        def serialize_test_record(collection)
          test_ids = collection.map { |row| row[:test_id] }
          performed = first_test_statuses(test_ids, 4)
          authorized = first_test_statuses(test_ids, 5)
          users = users_by_id((performed.values + authorized.values).map(&:creator))
          statuses = Status.where(id: collection.flat_map { |row| [row[:test_status_id], row[:order_status_id]] }.uniq)
                           .index_by(&:id)
          collection.map do |hash|
            performed_by = performed[hash[:test_id]]
            authorized_by = authorized[hash[:test_id]]
            {
              test_id: hash[:test_id],
              patient_id: hash[:patient_no],
              visit_no: hash[:visit_no],
              patient_name: hash[:patient_name],
              dob: hash[:dob],
              ward: hash[:ward],
              accession_number: hash[:accession_number],
              specimen: hash[:specimen],
              receipt_date: hash[:order_status_created_date],
              test: hash[:test_type],
              test_status: statuses[hash[:test_status_id]]&.name,
              test_status_date: hash[:test_status_created_date],
              order_status: statuses[hash[:order_status_id]]&.name,
              department: hash[:department],
              rejection_reason: hash[:status_rejection_reason],
              person_talked_to: hash[:status_person_talked_to],
              performed_by: performed_by.nil? ? '' : fullname(users, performed_by.creator),
              completed_date: performed_by.nil? ? '' : performed_by.created_date,
              authorized_by: authorized_by.nil? ? '' : fullname(users, authorized_by.creator),
              authorized_date: authorized_by.nil? ? '' : authorized_by.created_date,
              created_date: hash[:test_created_date],
              tat: authorized_by.nil? ? 'N/A' : tat(hash[:test_created_date], authorized_by.created_date),
              remarks: '',
              result_date: hash[:result_date].present? ? hash[:result_date] : '',
              results: results(hash)
            }
          end
        end
        # rubocop:enable Metrics/MethodLength, Metrics/AbcSize

        # { indicator name => result } in indicator order; a later result for the same indicator wins
        def results(row)
          JSON.parse(row[:results_json]).each_with_object({}) do |(indicator, value), results|
            results[indicator] = value.nil? ? '' : value
          end
        end

        # Earliest (lowest id) test status of each test with the given status, as `TestStatus.where(...).first` does
        def first_test_statuses(test_ids, status_id)
          test_ids.each_slice(5000).each_with_object({}) do |ids, first|
            TestStatus.where(test_id: ids, status_id:).order(:id).each { |status| first[status.test_id] ||= status }
          end
        end

        def users_by_id(user_ids)
          User.includes(:person).where(id: user_ids.uniq).index_by(&:id)
        end

        def fullname(users, user_id)
          (users[user_id] || User.find(user_id))&.person&.fullname
        end

        def tat(start_date, end_date)
          diff = end_date - start_date
          Time.at(diff.to_i).utc.strftime('%H:%M:%S')
        end

        def serialize_patient_record(collection)
          merged_tests = []
          grouped_tests = collection.group_by { |test| test[:accession_number] }
          grouped_tests.each do |_accession_number, group|
            merged_test = group.first.clone
            test_type = group.map { |test| test[:test_type] }
            merged_tests << {
              test_id: merged_test[:test_id],
              patient_no: merged_test[:patient_no],
              patient_name: merged_test[:patient_name],
              accession_number: merged_test[:accession_number],
              specimen: merged_test[:specimen],
              test_type: test_type.uniq,
              dob: merged_test[:dob],
              gender: merged_test[:gender]
            }
          end
          merged_tests
        end

        def report_utils
          Reports::Moh::ReportUtils
        end
      end
    end
  end
end
