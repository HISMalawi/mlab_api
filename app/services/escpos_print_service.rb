# frozen_string_literal: true

# Service for generating ESC/POS result slips for receipt-style thermal printers
# (e.g. the built-in printer of an Android POS terminal)
module EscposPrintService
  # Characters per line (font A) for each paper width
  LINE_WIDTHS = { '80mm' => 48, '58mm' => 32 }.freeze

  ESC = "\x1B"
  GS = "\x1D"
  INIT = "#{ESC}@"
  ALIGN_LEFT = "#{ESC}a\x00"
  ALIGN_CENTER = "#{ESC}a\x01"
  BOLD_ON = "#{ESC}E\x01"
  BOLD_OFF = "#{ESC}E\x00"
  SIZE_NORMAL = "#{GS}!\x00"
  SIZE_DOUBLE_HEIGHT = "#{GS}!\x01"
  FEED_AND_CUT = "#{ESC}d\x04#{GS}V\x42\x00"

  class << self
    def generate_report(order, test_ids, dimension = '80mm', is_cross_match: false)
      width = LINE_WIDTHS[dimension] || LINE_WIDTHS['80mm']
      person = order.encounter.client.person
      tests = test_ids.present? ? Test.where(id: test_ids, order_id: order.id) : order.tests
      facility = GlobalService.current_location
      out = +''

      out << INIT << ALIGN_CENTER << BOLD_ON << SIZE_DOUBLE_HEIGHT
      out << line(is_cross_match ? 'CROSSMATCH RESULT' : 'LABORATORY RESULT', width)
      out << SIZE_NORMAL << BOLD_OFF
      out << line(facility&.name, width) if facility&.name.present?
      out << line("Printed: #{Time.current.strftime('%d-%b-%Y %H:%M')}", width)
      out << ALIGN_LEFT << divider(width)

      out << field('Patient', person.fullname, width)
      out << field('Patient ID', order.encounter.client.id, width)
      out << field('Sex/DOB', "#{person.sex} #{person.date_of_birth&.strftime('%d-%b-%Y')}", width)
      out << field('Ward', order.requesting_ward.presence || 'N/A', width)
      out << field('Accession', order.accession_number, width)
      out << divider(width)

      if is_cross_match
        out << BOLD_ON
        out << field('Donor Unit No', donor_unit_number(tests) || 'N/A', width)
        out << field('ABO/Rh Group', abo_rh_group(order) || 'N/A', width)
        out << BOLD_OFF
      end

      tests.each do |test|
        out << BOLD_ON << line(test.test_type&.name, width) << BOLD_OFF
        results = test_results(test)
        out << line('  No results entered', width) if results.empty?
        results.each do |result|
          out << field("  #{result[:name]}", [result[:value], result[:unit]].compact_blank.join(' '), width)
        end
      end
      out << divider(width)

      technician = User.current
      out << field('Tech', technician ? "#{technician.person&.fullname} (#{technician.username})" : 'N/A', width)
      out << line('Signature: ____________________', width)
      out << barcode(order.accession_number)
      out << FEED_AND_CUT

      out.force_encoding(Encoding::BINARY)
    end

    private

    def donor_unit_number(tests)
      test_ids = tests.map(&:id)
      PostCrossmatchProcess.where(test_id: test_ids).where.not(pack_number: [nil, '']).first&.pack_number ||
        PackNumberLog.where(test_id: test_ids).order(:created_date).last&.pack_number
    end

    def abo_rh_group(order)
      grouping_test_type_ids = TestType.where(nlims_code: 'NLIMS_TT_0029_MWI')
                                       .or(TestType.where(name: 'ABO And RhD Blood Grouping')).pluck(:id)
      grouping_test_ids = Test.where(test_type_id: grouping_test_type_ids, order_id: order.id).pluck(:id)
      TestResult.where(
        test_id: grouping_test_ids,
        test_indicator_id: TestIndicator.where(name: 'Grouping').pluck(:id)
      ).last&.value
    end

    def test_results(test)
      results = TestResult.joins(:test_indicator).where(test_id: test.id).order(:id)
                          .select('test_results.id, test_results.value, test_results.test_indicator_id,
                                   test_indicators.name, test_indicators.preferred_name')
      # keep the latest result for each indicator
      results.index_by(&:test_indicator_id).values.reject { |result| result.value.blank? }.map do |result|
        {
          name: GlobalService.display_name(result.name, result.preferred_name),
          value: result.value,
          unit: TestTypeTestIndicator.find_by(test_types_id: test.test_type_id,
                                              test_indicators_id: result.test_indicator_id)&.unit
        }
      end
    end

    def field(label, value, width)
      line("#{label}: #{value}", width)
    end

    def divider(width)
      "#{'-' * width}\n"
    end

    # Receipt printers only handle single byte text and do not wrap on word boundaries
    def line(text, width)
      text = ActiveSupport::Inflector.transliterate(text.to_s).gsub(/[^\x20-\x7E]/, '?')
      return "\n" if text.empty?

      "#{text.scan(/.{1,#{width}}/).join("\n")}\n"
    end

    def barcode(data)
      data = data.to_s.gsub(/[^\x20-\x7A]/, '')
      return '' if data.empty?

      payload = "{B#{data}"
      # height 60 dots, module width 2, no human readable text, CODE128
      "#{ALIGN_CENTER}#{GS}h\x3C#{GS}w\x02#{GS}H\x00#{GS}k\x49#{payload.bytesize.chr}#{payload}\n" \
        "#{line(data, 48)}#{ALIGN_LEFT}"
    end
  end
end
