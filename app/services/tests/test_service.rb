# frozen_string_literal: true

# Module for managing tests related activities such as search, client report based on the test
module Tests
  # Class for managing tests related activities
  class TestService
    # rubocop:disable Metrics/AbcSize
    # rubocop:disable Metrics/MethodLength
    def initialize(params = {})
      @query = params[:search]
      @department_id = if params[:department_id].present?
                         params[:department_id]
                       else
                         Department.find_by(name: 'Lab Reception').id
                       end
      @test_status = params[:status]
      @start_date = params[:start_date]
      @end_date = params[:end_date]
      @facility_sections = params[:facility_sections].present? ? params[:facility_sections].split(',') : []
      @per_page = (params[:per_page] || 25).to_i
      @page = (params[:page] || 1).to_i
      @lab_location = params[:lab_location] || 1
      @use_elasticsearch = AppSetting.find_by(name: 'use_elasticsearch')&.value == 'true'
    end
    # rubocop:enable Metrics/AbcSize
    # rubocop:enable Metrics/MethodLength

    def find_tests
      tests = @query.present? || @facility_sections.present? ? search_tests : Test.all
      tests = filter_by_date(tests, @start_date, @end_date) if @start_date.present?
      tests = filter_by_lab_location(tests, @lab_location)
      if @department_id.present? && not_reception?(@department_id)
        tests = tests.where(test_type_id: TestType.where(department_id: @department_id).pluck(:id))
      end
      tests = search_by_test_status(tests, @test_status) if @test_status.present?
      tests_ = tests
      tests = tests.order('tests.created_date DESC').page(@page).per(@per_page + 1)
      tests = tests_.order('tests.created_date DESC').limit(@per_page) if tests.empty? && @query.present?
      records = Report.find_by_sql(query(process_ids(tests.pluck('id'))))
      {
        data: serialize_tests(records),
        meta: {
          current_page: @page,
          next_page: records.count > @per_page ? @page + 1 : @page,
          prev_page: @page - 1,
          total_pages: records.count > @per_page ? @page + 1 : @page,
          total_count: records.count > @per_page ? @per_page * (@page + 1) : ((@per_page * (@page - 1)) + records.count)
        }
      }
    end

    def find(test_id)
      record = Report.find_by_sql(query(process_ids([test_id]))).first
      raise 'Could not find test record' if record.nil?

      serialize_test(record, is_test_list: false)
    end

    def serialize_tests(records, is_test_list: true, is_client_report: false)
      data = []
      records.each do |record|
        data.push(serialize_test(record, is_test_list:, is_client_report:))
      end
      data
    end

    def process_ids(ids)
      ids.empty? ? "('unknown')" : "(#{ids.join(', ')})"
    end

    def query(tests_ids)
      verified_status_id = Status.find_by(name: 'verified')&.id || 0
      "SELECT
          t.id,
          t.order_id,
          t.voided,
          (SELECT vts.created_date
             FROM test_statuses vts
            WHERE vts.test_id = t.id
              AND vts.status_id = #{verified_status_id}
              AND vts.voided = 0
            ORDER BY vts.created_date DESC
            LIMIT 1) AS verified_date,
          e.client_history,
          t.test_type_id,
          c.id AS patient_no,
          p.first_name,
          p.middle_name,
          p.last_name,
          p.sex,
          o.requested_by,
          o.encounter_id,
          p.date_of_birth,
          p.birth_date_estimated,
          o.id AS order_id,
          o.accession_number,
          o.tracking_number,
          et.name AS request_origin,
          t.created_date,
          t.test_panel_id,
          t.method_of_testing,
          tp.name AS test_panel_name,
          tp.preferred_name as test_panel_preferred_name,
          tp.nlims_code as test_panel_nlims_code,
          tt.name AS test_type,
          tt.preferred_name AS test_type_preferred_name,
          tt.nlims_code AS test_type_nlims_code,
          fs.name AS requesting_ward,
          ost.id AS o_status_id,
          ost.name AS o_status,
          tst.id AS t_status_id,
          tst.name AS t_status,
          sp.name AS specimen,
          sp.preferred_name AS sp_preferred_name,
          sp.id AS specimen_id,
          t.lab_location_id
        FROM
      tests t
          INNER JOIN
      test_types tt ON tt.id = t.test_type_id
          AND tt.retired = 0
          INNER JOIN
      specimen sp ON t.specimen_id = sp.id AND sp.retired = 0
          INNER JOIN
      orders o ON t.order_id = o.id AND o.voided = 0
          AND t.voided = 0
          INNER JOIN
      encounters e ON e.id = o.encounter_id AND e.voided = 0
          LEFT JOIN
      encounter_types et ON e.encounter_type_id = et.id AND et.voided = 0
          LEFT JOIN
      facility_sections fs ON fs.id = e.facility_section_id
          INNER JOIN
      clients c ON c.id = e.client_id AND c.voided = 0
          INNER JOIN
      people p ON p.id = c.person_id AND p.voided = 0
          LEFT JOIN
      test_panels tp ON tp.id = t.test_panel_id AND tp.retired = 0
          INNER JOIN
      statuses tst ON tst.id = t.status_id
		      INNER JOIN
	    statuses ost ON ost.id = o.status_id
        WHERE t.id IS NOT NULL AND t.id IN #{tests_ids} ORDER BY t.id DESC"
    end

    def completed_by(test_id)
      status_id = Status.where(name: 'completed').first&.id
      test_status_trail = TestStatus.find_by_sql("
        SELECT
            u.id, u.username, status_id
        FROM
            test_statuses ts
                INNER JOIN
            users u ON u.id = ts.creator
        WHERE
            ts.status_id = #{status_id} AND ts.test_id = #{test_id} LIMIT 1
      ")
      response = {}
      unless test_status_trail.empty?
        trail = test_status_trail[0]
        response[:id] = trail['id']
        response[:username] = trail['username']
        response[:is_super_admin] = super_admin?(trail['id'])
        response[:status_id] = trail['status_id']
      end
      response
    end

    def super_admin?(user_id)
      roles = UserRoleMapping.joins(:role).where(user_id:).pluck('roles.name')
      (roles.map!(&:downcase) & %w[superuser superadmin]).any?
    end

    def client_report(client, from = Date.today, to = Date.today, order_id = nil, encounter_id = nil)
      if encounter_id.present?
        c_join = ''
        where_c = "e.id = #{encounter_id}"
      else
        where_c = "o.id = #{order_id}"
        c_join = ' INNER JOIN clients c ON c.id = e.client_id AND c.voided = 0'
        if order_id.present?
          c_join = ''
        elsif order_id.blank? && from.blank?
          where_c = "c.id = #{client}"
        elsif order_id.blank? && !from.blank?
          where_c = "o.created_date BETWEEN '#{Date.parse(from).beginning_of_day}'
            AND '#{Date.parse(to).end_of_day}' AND c.id = #{client}"
        end
      end
      orders = Order.find_by_sql("
      SELECT
          o.id,
          o.encounter_id,
          pr.name AS priority,
          o.accession_number,
          o.tracking_number,
          o.sample_collected_time,
          o.created_date,
          et.name AS request_origin,
          fs.name AS requesting_ward,
          o.requested_by,
          ost.name AS o_status
      FROM
          orders o
              INNER JOIN
          encounters e ON e.id = o.encounter_id AND e.voided = 0
              LEFT JOIN
          encounter_types et ON e.encounter_type_id = et.id
              AND et.voided = 0
            #{c_join}  INNER JOIN
          priorities pr ON pr.id = o.priority_id
              LEFT JOIN
          facility_sections fs ON fs.id = e.facility_section_id
              INNER JOIN
          statuses ost ON ost.id = o.status_id
      WHERE
        #{where_c} ORDER BY o.id DESC
      ")
      orders_serializer(orders, client)
    end

    private

    # The search only looks at the patient name, the facility section and the accession number. It narrows the
    # tests down first, the other filters (dates, status, lab location, department) are applied afterwards.
    def search_tests
      tests = @query.present? ? query_tests : Test.all
      return tests if @facility_sections.blank?

      tests.where(order_id: orders_in_facility_sections(FacilitySection.where(name: @facility_sections).select(:id)))
    end

    def query_tests
      tests_by_identifier || (@use_elasticsearch ? use_elasticsearch_search : use_native_search)
    end

    # An accession or tracking number identifies an order, so it is looked up in the database in both search modes.
    def tests_by_identifier
      return unless Tests::SearchQuery.identifier?(@query)

      query = Tests::SearchQuery.normalize(@query)
      accession_numbers = [query, "#{GlobalService.current_location&.code}#{query}"]
      order_ids = Order.where(accession_number: accession_numbers).ids | Order.where(tracking_number: query).ids
      Test.where(order_id: order_ids) if order_ids.any?
    end

    # Falls back to the database when Elasticsearch is unavailable, fails or does not know the patient (for
    # example because the index is behind), so a patient that exists is never reported as not found.
    def use_elasticsearch_search
      ids = archive_department?(@department_id) ? [] : elasticsearch_test_ids
      ids.empty? ? use_native_search : Test.where(id: ids)
    end

    def elasticsearch_test_ids
      es = ElasticSearchService.new
      es.ping ? es.search(@query, @facility_sections) : []
    rescue StandardError => e
      Rails.logger.error("Elasticsearch search failed, using native search: #{e.message}")
      []
    end

    # Same matching rules as the Elasticsearch search: with high accuracy the words typed have to match the
    # patient name exactly and similar sounding names are only considered when there is no exact match.
    def use_native_search
      tests = Test.where(order_id: orders_of_people(matching_person_ids))
      facility_section_ids = FacilitySection.where(name: Tests::SearchQuery.normalize(@query)).ids
      return tests if facility_section_ids.empty?

      tests.or(Test.where(order_id: orders_in_facility_sections(facility_section_ids)))
    end

    def matching_person_ids
      tokens = Tests::SearchQuery.name_tokens(@query)
      person_ids = Person.matching_exact_names(tokens).ids
      return person_ids | Person.matching_similar_names(tokens).ids unless Tests::SearchQuery.high_accuracy?

      orders_of_people(person_ids).exists? ? person_ids : Person.close_name_ids(tokens)
    end

    def orders_of_people(person_ids)
      client_ids = Client.where(person_id: person_ids).select(:id)
      Order.where(encounter_id: Encounter.where(client_id: client_ids).select(:id))
    end

    def orders_in_facility_sections(facility_section_ids)
      Order.where(encounter_id: Encounter.where(facility_section_id: facility_section_ids).select(:id))
    end

    def not_reception?(department_id)
      Department.find(department_id).name != 'Lab Reception' && !archive_department?(department_id)
    end

    def archive_department?(department_id)
      Department.find(department_id).name == 'Archives'
    end

    def search_by_test_status(tests, status)
      status_id = Status.find_by(name: status)&.id
      status_id ||= Status.find_by(name: 'test-rejected')&.id if status.downcase == 'rejected'
      tests.where(status_id:)
    end

    def filter_by_date(tests, start_date, end_date)
      end_date = end_date.present? ? end_date : Date.today.strftime('%Y-%m-%d')
      tests.where('created_date >= ? AND created_date <= ?', start_date.to_date.beginning_of_day,
                  end_date.to_date.end_of_day)
    end

    def filter_by_lab_location(tests, lab_location_id)
      return tests if validate_lab_location(lab_location_id)

      tests.where(lab_location_id:)
    end

    def validate_lab_location(lab_location_id)
      lab_location_id == '0' ||
        lab_location_id.blank? ||
        LabLocation.find_by(id: lab_location_id)&.name == 'Wards'
    end

    def machine_oriented?(test_type_id)
      !InstrumentTestTypeMapping.where(test_type_id:).empty?
    end

    def test_indicators(test_id, test_type_id, sex, dob)
      json_response = []
      test_type = TestType.find(test_type_id)
      ordered_format = Tests::FormatService.format_for(test_type.name)
      records = TestIndicator.find_by_sql("
                  SELECT
                    ti.id, ti.name, ttim.test_indicator_type, ti.nlims_code, ti.preferred_name,
                    ttim.unit, ti.description, tr.id AS result_id,
                    tr.value, tr.result_date, tr.machine_name, tr.machine_name_source, ttim.test_types_id
                  FROM test_indicators ti
                  INNER JOIN
                    test_type_indicator_mappings ttim ON ttim.test_indicators_id = ti.id AND ttim.voided = 0 AND (ttim.disabled IS NULL OR ttim.disabled = 0) AND ti.retired = 0
                  LEFT JOIN test_results tr ON ti.id = tr.test_indicator_id
                    AND ti.retired = 0 AND tr.voided = 0 AND tr.test_id = #{test_id}
                  WHERE ttim.test_types_id = #{test_type_id}")
      records.each do |record|
        if ordered_format
          ordered_format[record['name'].upcase] = test_indicator_seriliazer(record, sex, dob)
        else
          json_response << test_indicator_seriliazer(record, sex, dob)
        end
      end
      json_response = Tests::FormatService.to_array(ordered_format) if ordered_format
      json_response
    end

    def test_indicator_seriliazer(test_indicator, sex, dob)
      {
        id: test_indicator['id'],
        name: test_indicator['name'],
        preferred_name: test_indicator['preferred_name'],
        nlims_code: test_indicator['nlims_code'],
        test_indicator_type: test_indicator['test_indicator_type'],
        unit: test_indicator['unit'],
        description: test_indicator['description'],
        result: result_seriliazer(
          test_indicator['result_id'],
          test_indicator['value'],
          test_indicator['result_date'],
          test_indicator['machine_name'],
          test_indicator['machine_name_source']
        ),
        indicator_ranges: indicator_ranges(test_indicator, sex, dob)
      }
    end

    # Add x to the indicator unit to separate result and unit for nummeric unit
    def add_x_to_test_indicator_unit(unit)
      return unit if unit.nil? || unit.blank?

      unit = remove_leading_asterisk(unit)
      return unit unless starts_with_number?(unit)

      "x#{unit}"
    end

    def starts_with_number?(string)
      !!(string =~ /^\d/)
    end

    def remove_leading_asterisk(string)
      string = string.strip
      string.start_with?('*') ? string[1..] : string
    end

    def result_seriliazer(id, value, result_date, machine_name, machine_name_source = nil)
      return {} if id.nil?

      { id:, value:, result_date:, machine_name:, machine_name_source: }
    end

    def indicator_ranges(test_indicator, sex, dob)
      test_indicator_id = test_indicator['id']
      test_indicator_type = test_indicator['test_indicator_type']
      age = calculate_age(dob)
      sex = full_sex(sex)
      ranges = TestIndicatorRange.where(test_indicator_id:, test_type_id: test_indicator['test_types_id'])
      if test_indicator_type&.downcase == 'numeric'
        ranges = ranges.where("#{age} BETWEEN min_age AND max_age AND (sex = '#{sex}' OR sex = 'both')")
      end
      unique_ranges = ranges.uniq { |range| [range.test_indicator_id, range.value] }
      unique_ranges.map do |range|
        map_indicator_range(range)
      end
    end

    # rubocop:disable Metrics/MethodLength
    def map_indicator_range(range)
      {
        id: range.id,
        test_indicator_id: range.test_indicator_id,
        sex: range.sex,
        min_age: range.min_age,
        max_age: range.max_age,
        lower_range: range.lower_range,
        upper_range: range.upper_range,
        interpretation: range.interpretation,
        value: range.value
      }
    end
    # rubocop:enable Metrics/MethodLength

    def full_sex(sex)
      sex.downcase == 'f' ? 'Female' : 'Male'
    end

    def calculate_age(dob)
      today = Date.today
      years_difference = today.year - dob.year
      years_difference -= 1 if (today.month < dob.month) || (today.month == dob.month && today.day < dob.day)
      years_difference += 1 if years_difference.zero?
      years_difference
    end

    def expected_tat(test_type_id)
      ExpectedTat.where(test_type_id:).select('id, test_type_id, value, unit').first
    end

    # rubocop:disable Metrics/MethodLength
    def test_status_trail(test_id)
      records = TestStatus.find_by_sql("
        SELECT
          ts.id,
          ts.test_id AS record_id,
          ts.status_id,
          ts.created_date,
          s.id AS s_id,
          s.name AS s_name,
          u.username,
          p.first_name,
          p.last_name,
          sr.id AS sr_id,
          sr.description
        FROM
          test_statuses ts
              INNER JOIN
          statuses s ON s.id = ts.status_id
              INNER JOIN
          users u ON u.id = ts.creator
              INNER JOIN
          people p ON p.id = u.person_id
              LEFT JOIN
          status_reasons sr ON sr.id = ts.status_reason_id
        WHERE
          ts.test_id = #{test_id}
      ")
      status_trail_serializer(records)
    end
    # rubocop:enable Metrics/MethodLength

    # rubocop:disable Metrics/MethodLength
    def order_status_trail(order_id)
      records = OrderStatus.find_by_sql("
        SELECT
          os.id,
          os.order_id AS record_id,
          os.status_id,
          os.created_date,
          s.id AS s_id,
          s.name AS s_name,
          u.username,
          p.first_name,
          p.last_name,
          sr.id AS sr_id,
          sr.description
        FROM
          order_statuses os
              INNER JOIN
          statuses s ON s.id = os.status_id
              INNER JOIN
          users u ON u.id = os.updated_by
              INNER JOIN
          people p ON p.id = u.person_id
              LEFT JOIN
          status_reasons sr ON sr.id = os.status_reason_id
        WHERE
          os.order_id = #{order_id}
      ")
      status_trail_serializer(records)
    end
    # rubocop:enable Metrics/MethodLength

    def status_change_initiator(record)
      {
        username: record['username'],
        first_name: record['first_name'],
        last_name: record['last_name']
      }
    end

    def status_serializer(record)
      {
        id: record['s_id'],
        name: record['s_name']
      }
    end

    def status_reason_serializer(record)
      return {} if record['sr_id'].nil?

      { id: record['sr_id'], description: record['description'] }
    end

    def client_serializer(record)
      {
        id: record['patient_no'],
        first_name: record['first_name'],
        middle_name: record['middle_name'].present? || record['middle_name']&.downcase == 'unknown' ? record['middle_name'] : '',
        last_name: record['last_name'],
        sex: record['sex'],
        date_of_birth: record['date_of_birth'],
        birth_date_estimated: record['birth_date_estimated'],
        client_history: record['client_history']
      }
    end

    # rubocop:disable Metrics/MethodLength
    def status_trail_serializer(records)
      json_response = []
      records.each do |record|
        json_response << {
          id: record['id'],
          test_id: record['record_id'],
          status_id: record['status_id'],
          created_date: record['created_date'],
          status: status_serializer(record),
          initiator: status_change_initiator(record),
          status_reason: status_reason_serializer(record)
        }
      end
      json_response
    end
    # rubocop:enable Metrics/MethodLength

    # Fetch ward change trail for an encounter
    def ward_change_trail(encounter_id)
      return [] unless encounter_id

      encounter = Encounter.includes(
        :ward_change_trails,
        ward_change_trails: %i[previous_facility_section new_facility_section changer]
      ).find_by(id: encounter_id)

      return [] unless encounter

      encounter.ward_change_trails.order(changed_at: :desc).map do |trail|
        {
          id: trail.id,
          encounter_id: trail.encounter_id,
          previous_ward: trail.previous_facility_section&.name,
          previous_ward_id: trail.previous_facility_section_id,
          new_ward: trail.new_facility_section&.name,
          new_ward_id: trail.new_facility_section_id,
          changed_by: trail.changed_by_name || trail.changer&.username,
          changed_by_id: trail.changed_by,
          changed_at: trail.changed_at,
          reason: trail.reason
        }
      end
    end

    def suscept_test_result(test_id)
      Tests::CultureSensivityService.get_drug_susceptibility_test_results(test_id)
    end

    def culture_observation(test_id)
      Tests::CultureSensivityService.culture_observation(test_id)
    end

    def orders_serializer(records, client_id)
      client_record = client(client_id)
      orders = []
      records.each do |record|
        tests = Test.where(order_id: record['id']).order(id: :desc)
        orders << order_serializer(record, tests)
      end
      {
        client: {
          person: client_serializer(client_record),
          client_identifiers: []
        },
        orders: orders.sort_by { |order| order[:id] }
      }
    end

    def client(id)
      Client.joins(:person).where(id:).select('
        clients.id AS patient_no, first_name, middle_name, last_name, sex, date_of_birth, birth_date_estimated
      ').first
    end

    def print_count(order_id)
      ClientOrderPrintTrail.where(order_id:).count
    end

    def specimen(id)
      Specimen.where(id:).first&.name
    end

    def test_types(id)
      test_types = TestType.joins(:department).where(id:)
                           .select('test_types.name, test_types.preferred_name, departments.name AS department, print_device')
      test_types.map do |type|
        {
          name: type['name'],
          department: type['department'],
          print_device: type['print_device'],
          preferred_name: type['preferred_name']
        }
      end
    end

    def order_serializer(record, tests)
      {
        id: record['id'],
        encounter_id: record['encounter_id'],
        priority: record['priority'],
        accession_number: record['accession_number'],
        tracking_number: record['tracking_number'],
        requested_by: record['requested_by'],
        collected_by: '',
        sample_collection_time: record['sample_collected_time'],
        created_date: record['created_date'],
        request_origin: record['request_origin'],
        requesting_ward: record['requesting_ward'],
        order_status: record['o_status'],
        specimen: specimen(tests.first.specimen_id),
        specimen_preferred_name: Specimen.find_by(id: tests.first.specimen_id)&.preferred_name,
        order_status_trail: order_status_trail(record['id']),
        test_types: test_types(tests.pluck('test_type_id')),
        tests: serialize_tests(
          Report.find_by_sql(query(process_ids(tests.pluck('id')))), is_test_list: false, is_client_report: true
        ),
        print_count: print_count(record['id'])
      }
    end

    def rejection_reason(test_id, order_id)
      status_ids = Status.where(name: %w[test-rejected rejected voided not-done])&.ids
      status_reason = TestStatus.find_by(test_id:, status_id: status_ids)
      status_reason ||= OrderStatus.find_by(order_id:, status_id: Status.find_by_name('specimen-rejected')&.id)
      StatusReason.find_by(id: status_reason&.status_reason_id)&.description || ''
    end

    def serialize_test(record, is_test_list: true, is_client_report: false)
      json = {
        id: record['id'],
        encounter_id: record['encounter_id'],
        order_id: record['order_id'],
        specimen_id: record['specimen_id'],
        specimen_type: record['specimen'],
        specimen_preferred_name: record['sp_preferred_name'],
        test_panel_id: record['test_panel_id'],
        test_panel_name: record['test_panel_name'],
        test_panel_preferred_name: record['test_panel_preferred_name'],
        test_panel_nlims_code: record['test_panel_nlims_code'],
        created_date: record['created_date'],
        verified_date: record['verified_date'],
        request_origin: record['request_origin'],
        requesting_ward: record['requesting_ward'],
        accession_number: record['accession_number'],
        test_type_id: record['test_type_id'],
        test_type_name: record['test_type'],
        test_type_preferred_name: record['test_type_preferred_name'],
        test_type_nlims_code: record['test_type_nlims_code'],
        method_of_testing: record['method_of_testing'],
        tracking_number: record['tracking_number'],
        voided: record['voided'],
        requested_by: record['requested_by'],
        completed_by: record['t_status'] == 'completed' && is_client_report == false ? completed_by(record['id']) : {},
        client: client_serializer(record),
        status: record['t_status'],
        order_status: record['o_status'],
        lab_location: LabLocation.where(id: record['lab_location_id']).first,
        post_crossmatch_process: PostCrossmatchProcess.find_by(test_id: record['id']),
        # ABO test whose results have to be entered before this cross-match's (see Tests::AboCrossMatchRule)
        awaiting_abo_test_id: is_client_report ? nil : Tests::AboCrossMatchRule.awaiting_abo_id(record)
      }
      return json if is_test_list

      unless is_client_report
        abo_rule = Tests::AboCrossMatchRule
        json[:abo_result] = abo_rule.abo_result_for(record)
        # Warnings on result entry (never blocking): a pack that does not suit the patient's blood group, and an
        # ABO grouping that differs from the order's earlier ABO result
        json[:blood_compatibility] = Tests::BloodCompatibility.for_patient(abo_rule.patient_group_value(json[:abo_result]))
        json[:previous_abo_result] = abo_rule.previous_abo_result_for(record)
      end

      if %w[test-rejected rejected not-done voided].include?(record['t_status'].downcase)
        json[:rejection_reason] = rejection_reason(record['id'], record['order_id'])
      end

      json[:is_machine_oriented] = machine_oriented?(record['test_type_id']) unless is_client_report
      json[:result_remarks] = Remark.where(tests_id: record['id']).first
      json[:indicators] = test_indicators(record['id'], record['test_type_id'], record['sex'], record['date_of_birth'])
      json[:expected_turn_around_time] = expected_tat(record['test_type_id']) unless is_client_report
      json[:status_trail] = test_status_trail(record['id'])
      json[:order_status_trail] = order_status_trail(record['order_id']) unless is_client_report
      json[:ward_change_trail] = ward_change_trail(record['encounter_id']) if is_client_report
      json[:suscept_test_result] = suscept_test_result(record['id'])
      json[:culture_observation] = culture_observation(record['id']) unless is_client_report
      json[:test_attributes] = TestAttributeValue.values_for_test(record['id'])
      json
    end
  end
end
