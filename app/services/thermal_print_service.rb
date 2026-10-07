# frozen_string_literal: true

# Service for generating thermal print labels for dual-format printing
module ThermalPrintService
  THERMAL_DIMENSIONS = {
    '80mm' => { width: 800, height: 2000 },
    '110mm' => { width: 1100, height: 2000 }
  }.freeze

  CROSSMATCH_FIELDS = %w[
    patient_name patient_id ward donor_unit_number
    abo_rh_group technician_id technician_signature
  ].freeze

  class << self
    def generate_crossmatch_label(order, test_ids, dimension = '80mm', print_layout: nil)
      if print_layout&.template_config.present?
        generate_from_layout(order, test_ids, dimension, print_layout)
      else
        generate_crossmatch_label_legacy(order, test_ids, dimension)
      end
    end

    def generate_blood_transfusion_label(order, test_ids, dimension = '80mm', print_layout: nil)
      if print_layout&.template_config.present?
        generate_from_layout(order, test_ids, dimension, print_layout)
      else
        generate_blood_transfusion_label_legacy(order, test_ids, dimension)
      end
    end

    def generate_generic_thermal_label(person, order, test_ids, dimension = '80mm', print_layout: nil)
      if print_layout&.template_config.present?
        generate_from_layout(order, test_ids, dimension, print_layout, person: person)
      else
        generate_detailed_patient_report(person, order, test_ids, dimension)
      end
    end

    # Legacy methods (original hardcoded implementations)
    def generate_crossmatch_label_legacy(order, test_ids, dimension = '80mm')
      dims = THERMAL_DIMENSIONS[dimension]
      label = ZebraPrinter::Label.new(dims[:width], dims[:height], 'T')

      person = order.encounter.client.person
      ward = order.encounter&.facility_section&.name
      accession_number = order.accession_number

      label.draw_text("CROSSMATCH RESULT", 20, 10, 0, 3, 2, 2)
      label.draw_text("Date: #{Date.today.strftime('%d-%b-%Y')}", 400, 10, 0, 2, 1, 1)

      label.draw_text("Patient: #{person.fullname}", 20, 50, 0, 2, 1, 1)
      label.draw_text("ID: #{order.encounter.client.uuid}", 20, 80, 0, 2, 1, 1)
      label.draw_text("Ward: #{ward}", 20, 110, 0, 2, 1, 1)

      label.draw_text("Accession: #{accession_number}", 20, 140, 0, 2, 1, 1)

      pack_abo_group = get_pack_abo_group(order)
      label.draw_text("ABO/Rh: #{pack_abo_group}", 20, 170, 0, 2, 1, 1)

      donor_unit = get_donor_unit_number(test_ids)
      label.draw_text("Donor Unit: #{donor_unit || 'N/A'}", 20, 200, 0, 2, 1, 1)

      label.draw_barcode(20, 240, 0, '1A', 2, 2, 60, false, accession_number.scan(/\d+/).first.to_i)

      current_user = User.current
      if current_user
        label.draw_text("Tech: #{current_user.person.fullname}", 20, 310, 0, 2, 1, 1)
        label.draw_text("ID: #{current_user.username}", 20, 340, 0, 2, 1, 1)
        label.draw_text("Signature: _____________", 20, 370, 0, 2, 1, 1)
      end

      compatibility = get_compatibility_status(test_ids)
      label.draw_text("Status: #{compatibility}", 20, 400, 0, 3, 2, 2) if compatibility.present?

      label.print(1)
    end

    def generate_blood_transfusion_label_legacy(order, test_ids, dimension = '80mm')
      dims = THERMAL_DIMENSIONS[dimension]
      label = ZebraPrinter::Label.new(dims[:width], dims[:height], 'T')

      person = order.encounter.client.person
      pack_abo_group = get_pack_abo_group(order)

      label.draw_text("BLOOD TRANSFUSION TAG", 20, 10, 0, 3, 2, 2)
      label.draw_text("Patient: #{person.fullname}", 20, 50, 0, 2, 1, 1)
      label.draw_text("ID: #{order.encounter.client.uuid}", 20, 80, 0, 2, 1, 1)
      label.draw_text("Blood Group: #{pack_abo_group}", 20, 110, 0, 2, 1, 1)

      donor_unit = get_donor_unit_number(test_ids)
      label.draw_text("Donor Unit: #{donor_unit || 'N/A'}", 20, 140, 0, 2, 1, 1)

      expiry_date = get_expiry_date(test_ids)
      label.draw_text("Expiry: #{expiry_date || 'N/A'}", 20, 170, 0, 2, 1, 1)

      barcode_data = donor_unit.present? ? donor_unit.to_s : order.accession_number.scan(/\d+/).first.to_i
      label.draw_barcode(20, 210, 0, '1A', 2, 2, 60, false, barcode_data)

      label.draw_text("CHECK COMPATIBILITY BEFORE TRANSFUSION", 20, 280, 0, 2, 1, 2)

      label.print(1)
    end

    def generate_generic_thermal_label_legacy(person, order, test_ids, dimension = '80mm')
      generate_detailed_patient_report(person, order, test_ids, dimension)
    end

    def generate_detailed_patient_report(person, order, test_ids, dimension = '80mm')
      dims = THERMAL_DIMENSIONS[dimension]
      label = ZebraPrinter::Label.new(dims[:width], dims[:height], 'T')

      y = 10
      lh  = 20   # normal line height
      lhs = 16   # small/secondary line height

      facility = GlobalService.current_location

      # ===== FACILITY HEADER (compact) =====
      label.draw_text(facility.name.to_s, 20, y, 0, 2, 1, 2)
      y += lh + 2

      facility_line = [facility.address, facility.phone].compact.reject(&:blank?).join(' | ')
      if facility_line.present?
        label.draw_text(facility_line, 20, y, 0, 1, 1, 1)
        y += lhs
      end

      # ===== REPORT META (compact) =====
      print_count = (order.print_count rescue nil) || 0
      label.draw_text("Report: #{Time.now.strftime('%d/%m/%Y %H:%M')}  |  Printed: #{print_count}", 20, y, 0, 1, 1, 1)
      y += lhs
      label.draw_text("Collected: #{order.sample_collected_time&.strftime('%d/%m/%Y %H:%M') || 'N/A'}", 20, y, 0, 1, 1, 1)
      y += lh + 4

      label.draw_line(20, y, dims[:width] - 40, 1)
      y += lh - 4

      # ===== PATIENT (packed: name/sex/age on one line, id/accession on next) =====
      label.draw_text("#{person.fullname} | #{person.sex} | #{calculate_age(person.date_of_birth)}", 20, y, 0, 1, 1, 1)
      y += lh
      label.draw_text("ID: #{order.encounter.client.uuid}  |  Accession: #{order.accession_number}", 20, y, 0, 1, 1, 1)
      y += lh

      address = (person.addresses&.first&.to_s rescue nil)
      if address.present?
        label.draw_text("Address: #{address}", 20, y, 0, 1, 1, 1)
        y += lhs
      end

      ward_name = (order.requesting_ward rescue 'Unknown')
      label.draw_text("Ward: #{ward_name}  |  Req By: #{order.requested_by}", 20, y, 0, 1, 1, 1)
      y += lh + 4

      label.draw_line(20, y, dims[:width] - 40, 1)
      y += lh - 4

      # ===== SPECIMEN (packed) =====
      specimen_info = (order.specimen_test_type[:specimen] rescue 'Unknown')
      label.draw_text("Specimen: #{specimen_info}  |  Reg: #{order.created_date&.strftime('%d/%m/%y %H:%M')}", 20, y, 0, 1, 1, 1)
      y += lh

      specimen_status = (order.specimen_status rescue nil) || (order.order_status rescue 'N/A')
      received_by     = (order.received_by rescue nil) || 'N/A'
      label.draw_text("Status: #{specimen_status}  |  Received By: #{received_by}", 20, y, 0, 1, 1, 1)
      y += lh + 4

      label.draw_line(20, y, dims[:width] - 40, 1)
      y += lh - 2

      # ===== TESTS, RESULTS & AUDIT TRAIL =====
      tests_to_print = test_ids.present? ? Test.where(id: test_ids).includes(:test_type) : order.tests.includes(:test_type)
      remarks_to_print = []

      tests_to_print.each do |test|
        break if y > dims[:height] - 100

        status_val = test.status rescue 'pending'
        status_symbol = get_status_symbol(status_val)
        label.draw_text("#{status_symbol} #{test.test_type.name}", 20, y, 0, 1, 1, 2)
        y += lh

        lab_section = test.test_type&.department&.name rescue nil
        label.draw_text("  Section: #{lab_section || 'N/A'}", 20, y, 0, 1, 1, 1)
        y += lhs

        # Indicators: one compact line per indicator instead of a 4-column table
        test.indicators.each do |indicator|
          break if y > dims[:height] - 100
          name  = indicator['name']
          value = indicator['result']&.dig('value')
          unit  = indicator['unit']
          range = indicator['range']
          line  = "  #{name}: #{value} #{unit}"
          line += " (#{range})" if range.present?
          label.draw_text(line, 20, y, 0, 1, 1, 1)
          y += lhs
        end if test.indicators.present?

        # Audit trail — small font, one compact line for authorised + one for performed
        auth_info = get_authorization_info(test)
        if auth_info
          label.draw_text("  Auth: #{auth_info[:authorised_by]} @ #{auth_info[:authorised_at]}", 20, y, 0, 1, 1, 1)
          y += lhs
          label.draw_text("  Perf: #{auth_info[:performed_by]} @ #{auth_info[:performed_at]}", 20, y, 0, 1, 1, 1)
          y += lhs
        end

        remark = (test.remarks rescue nil)
        remarks_to_print << "#{test.test_type.name}: #{remark}" if remark.present?

        y += 6 # gap between tests
      end

      # ===== TEST REMARKS =====
      if remarks_to_print.any? && y < dims[:height] - 80
        label.draw_line(20, y, dims[:width] - 40, 1)
        y += lhs
        label.draw_text("Remarks", 20, y, 0, 1, 1, 2)
        y += lhs
        remarks_to_print.each do |r|
          break if y > dims[:height] - 60
          label.draw_text("  #{r}", 20, y, 0, 1, 1, 1)
          y += lhs
        end
      end

      # ===== BARCODE + FOOTER =====
      if y < dims[:height] - 60
        label.draw_barcode(20, y + 10, 0, '1A', 2, 2, 50, false, order.accession_number.scan(/\d+/).first.to_i)
        y += 60
      end

      if y < dims[:height] - 20
        label.draw_text("Lab: #{facility.name} | #{order.accession_number}", 20, y, 0, 1, 1, 1)
      end

      label.print(1)
    end
    # New dynamic layout-driven generation
    def generate_from_layout(order, test_ids, dimension, print_layout, person: nil)
      dims = THERMAL_DIMENSIONS[dimension]
      label = ZebraPrinter::Label.new(dims[:width], dims[:height], 'T')

      person ||= order.encounter.client.person
      config = parse_layout_config(print_layout.template_config)

      return label.print(1) unless config

      y = 10
      line_height = 25

      # Header
      if config['header']
        label.draw_text(config['header'], 20, y, 0, 3, 2, 2)
        y += 35
      end

      # Date
      label.draw_text("Date: #{Date.today.strftime('%d-%b-%Y')}", dims[:width] - 250, 10, 0, 2, 1, 1)

      # Fields from template config
      fields = config['fields'] || []
      fields.each do |field|
        value = resolve_field_value(field, order, test_ids, person)
        next if value.nil? || value.to_s.strip.empty?

        label.draw_text("#{format_field_label(field)}: #{value}", 20, y, 0, 2, 1, 1)
        y += line_height
      end

      # Accession number (always included)
      label.draw_text("Accession: #{order.accession_number}", 20, y, 0, 2, 1, 1)
      y += line_height

      # Barcode if enabled
      if config['barcode']
        barcode_data = order.accession_number.scan(/\d+/).first.to_i
        label.draw_barcode(20, y + 10, 0, '1A', 2, 2, 60, false, barcode_data)
        y += 80
      end

      # Technician info (for crossmatch)
      if config['include_technician'] && User.current
        label.draw_text("Tech: #{User.current.person.fullname}", 20, y, 0, 2, 1, 1)
        y += line_height
        label.draw_text("ID: #{User.current.username}", 20, y, 0, 2, 1, 1)
        y += line_height
        label.draw_text("Signature: _____________", 20, y, 0, 2, 1, 1)
        y += line_height
      end

      # Warning message (for blood transfusion)
      if config['warning']
        label.draw_text(config['warning'], 20, y, 0, 2, 1, 2)
      end

      label.print(1)
    end

    private

    def parse_layout_config(template_config)
      return nil if template_config.blank?

      JSON.parse(template_config)
    rescue JSON::ParserError
      nil
    end

    def format_field_label(field)
      field.to_s.humanize
    end

    def resolve_field_value(field, order, test_ids, person)
      case field.to_s
      when 'patient_name', 'patient'
        person.fullname
      when 'patient_id'
        order.encounter.client.uuid
      when 'ward'
        order.encounter&.facility_section&.name
      when 'donor_unit_number', 'donor_unit'
        get_donor_unit_number(test_ids)
      when 'abo_rh_group', 'blood_group', 'abo_group'
        get_pack_abo_group(order)
      when 'expiry_date', 'expiry'
        get_expiry_date(test_ids)
      when 'technician_id', 'technician'
        User.current&.username
      when 'technician_signature', 'signature'
        '_____________'
      when 'accession_number', 'accession'
        order.accession_number
      when 'compatibility_status', 'status'
        get_compatibility_status(test_ids)
      when 'test_results'
        get_test_results(test_ids).map { |r| "#{r[:name]}: #{r[:value]}" }.join('; ')
      else
        nil
      end
    end

    def get_pack_abo_group(order)
      grouping_test_type_ids = TestType.where(nlims_code: 'NLIMS_TT_0029_MWI')
                                       .or(TestType.where(name: 'ABO And RhD Blood Grouping')).pluck(:id)
      pack_abo_group_test_ids = Test.where(test_type_id: grouping_test_type_ids, order_id: order.id).pluck(:id)

      TestResult.where(
        test_id: pack_abo_group_test_ids,
        test_indicator_id: TestIndicator.where(name: 'Grouping').pluck('id')
      ).last&.value
    end

    def get_donor_unit_number(test_ids)
      PostCrossmatchProcess.where(test_id: test_ids).where.not(pack_number: [nil, '']).first&.pack_number ||
        PackNumberLog.where(test_id: test_ids).order(:created_date).last&.pack_number
    end

    def get_compatibility_status(test_ids)
      post_crossmatch = PostCrossmatchProcess.where(test_id: test_ids).first
      post_crossmatch&.transfusion_outcome if post_crossmatch
    end

    def get_expiry_date(test_ids)
      post_crossmatch = PostCrossmatchProcess.where(test_id: test_ids).first
      post_crossmatch&.expiry_date&.strftime('%d-%b-%Y')
    end

    def get_test_results(test_ids)
      test_results = TestResult.joins(:test_indicator).where(test_id: test_ids)
                               .select(
                                 'test_results.id,
                                 test_indicators.id AS test_indicator_id,
                                 test_indicators.name,
                                 test_indicators.preferred_name,
                                 test_results.value'
                               )

      test_results.map do |test_result|
        {
          name: GlobalService.display_name(test_result.name, test_result.preferred_name),
          value: test_result.value
        }
      end
    end

    def calculate_age(date_of_birth)
      return 'Unknown' unless date_of_birth

      today = Date.today
      years = today.year - date_of_birth.year
      months = today.month - date_of_birth.month
      days = today.day - date_of_birth.day

      if days < 0
        months -= 1
        days += Date.new(today.year, today.month, 1).prev_day.day
      end

      if months < 0
        years -= 1
        months += 12
      end

      "#{years}y #{months}m #{days}d"
    end

    def get_authorization_info(test)
      return nil unless test

      auth_by = nil
      auth_at = nil
      perf_by = nil
      perf_at = nil

      test.status_trail&.each do |trail|
        status_name = trail.status&.name&.downcase
        user = trail.user
        next unless user

        if status_name&.include?('verif') || status_name&.include?('authoris')
          auth_by = user.person&.fullname || user.username
          auth_at = trail.created_date&.strftime('%d/%m/%Y %H:%M')
        elsif status_name&.include?('perform') || status_name&.include?('complete')
          perf_by = user.person&.fullname || user.username
          perf_at = trail.created_date&.strftime('%d/%m/%Y %H:%M')
        end
      end

      return nil unless auth_by || perf_by

      {
        authorised_by: auth_by || 'N/A',
        authorised_at: auth_at || 'N/A',
        performed_by: perf_by || 'N/A',
        performed_at: perf_at || 'N/A'
      }
    end

    def get_status_symbol(status)
      case status&.downcase
      when 'verified', 'completed'
        '✓'
      when 'pending', 'in_progress'
        '○'
      when 'rejected', 'voided'
        '✗'
      else
        '•'
      end
    end
  end
end