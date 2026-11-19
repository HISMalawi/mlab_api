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
    # Structured slip content, shared by the ESC/POS renderer below and the
    # printout/thermal_slip endpoint (rendered as an 80mm page and printed through
    # the device's print service, for built-in printers that ignore raw ESC/POS text)
    #
    # Accepts one order, or every order of a visit ("Print all tests for this
    # patient"), and groups the tests by order like the A4 patient report.
    def slip_data(orders, test_ids, is_cross_match: false)
      orders = Array(orders)
      order = orders.first
      person = order.encounter.client.person
      tests_by_order = orders.to_h do |o|
        [o, test_ids.present? ? Test.where(id: test_ids, order_id: o.id).to_a : o.tests.to_a]
      end
      all_tests = tests_by_order.values.flatten
      technician = User.current

      {
        title: is_cross_match ? 'CROSSMATCH RESULT' : 'LABORATORY RESULT',
        facility: GlobalService.current_location&.name,
        printed_at: Time.current.strftime('%d-%b-%Y %H:%M'),
        patient: {
          name: person.fullname,
          id: order.encounter.client.id,
          sex: person.sex,
          date_of_birth: person.date_of_birth&.strftime('%d-%b-%Y'),
          ward: order.requesting_ward.presence || 'N/A'
        },
        accession_number: order.accession_number,
        crossmatch: (if is_cross_match
                       { donor_unit_number: donor_unit_number(all_tests) || 'N/A',
                         abo_rh_group: orders.lazy.map { |o| abo_rh_group(o) }.find(&:present?) || 'N/A' }
                     end),
        orders: tests_by_order.map do |o, tests|
          {
            accession_number: o.accession_number,
            tests: tests.map do |test|
              { name: test.test_type&.name, results: test_results(test), remarks: test_remarks(test) }
            end
          }
        end,
        technician: technician ? "#{technician.person&.fullname} (#{technician.username})" : 'N/A'
      }
    end

    def generate_report(order, test_ids, dimension = '80mm', is_cross_match: false)
      width = LINE_WIDTHS[dimension] || LINE_WIDTHS['80mm']
      slip = slip_data(order, test_ids, is_cross_match:)
      all_tests = slip[:orders].flat_map { |o| o[:tests] }
      patient = slip[:patient]
      out = +''

      out << INIT << ALIGN_CENTER << BOLD_ON << SIZE_DOUBLE_HEIGHT
      out << line(slip[:title], width)
      out << SIZE_NORMAL << BOLD_OFF
      out << line(slip[:facility], width) if slip[:facility].present?
      out << line("Printed: #{slip[:printed_at]}", width)
      out << ALIGN_LEFT << divider(width)

      out << field('Patient', patient[:name], width)
      out << field('Patient ID', patient[:id], width)
      out << field('Sex/DOB', "#{patient[:sex]} #{patient[:date_of_birth]}", width)
      out << field('Ward', patient[:ward], width)
      out << divider(width)

      if slip[:crossmatch]
        out << BOLD_ON
        out << field('Donor Unit No', slip[:crossmatch][:donor_unit_number], width)
        out << field('ABO/Rh Group', slip[:crossmatch][:abo_rh_group], width)
        out << BOLD_OFF
      end

      slip[:orders].each do |o|
        out << field('Accession', o[:accession_number], width)
        o[:tests].each do |test|
          out << BOLD_ON << line(test[:name], width) << BOLD_OFF
          out << line('  No results entered', width) if test[:results].empty?
          test[:results].each do |result|
            out << field("  #{result[:name]}", [result[:value], result[:unit]].compact_blank.join(' '), width)
          end
        end
        out << divider(width)
      end

      out << BOLD_ON << line('Test Remarks', width) << BOLD_OFF
      remarked_tests = all_tests.select { |test| test[:remarks].any? }
      out << line('No remarks available for these tests.', width) if remarked_tests.empty?
      remarked_tests.each do |test|
        out << line(test[:name], width)
        test[:remarks].each { |remark| out << line("  #{remark}", width) }
      end
      out << divider(width)

      out << field('Tech', slip[:technician], width)
      out << line('Signature: ____________________', width)
      out << barcode(slip[:accession_number])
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

    REASON_LABELS = {
      'rejected' => 'Rejected Reason:',
      'test-rejected' => 'Rejected Reason:',
      'voided' => 'Voided Reason:',
      'not-done' => 'Not Done Reason:'
    }.freeze

    # Same content as the "Test Remarks" section of the A4 patient report:
    # the result remark plus the rejected/voided/not-done reason, if any
    def test_remarks(test)
      remarks = []
      remark = Remark.where(tests_id: test.id).first&.value
      remarks << plain_text(remark) if remark.present?

      reason = TestStatus.joins(:status).includes(:status_reason).where(test_id: test.id).order(:id)
                         .find { |trail| REASON_LABELS.key?(trail.status.name.to_s.downcase) }
      if reason
        remarks << "#{REASON_LABELS[reason.status.name.to_s.downcase]} #{reason.status_reason&.description}".strip
      end
      remarks.compact_blank
    end

    # Remarks are entered in a rich text editor; slips only carry plain text
    def plain_text(html)
      text = html.to_s.gsub(%r{<br\s*/?>|</p>|</div>|</li>}i, "\n")
      CGI.unescapeHTML(Rails::Html::FullSanitizer.new.sanitize(text)).split("\n").map(&:strip).compact_blank.join(' / ')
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
