# frozen_string_literal: true

# The module calls moh modules from moh folder
module Reports
  #  Moh service report generator service calls modules from moh folder
  module MohService
    class << self
      def report_indicators(department)
        case department.downcase
        when 'haematology'
          Reports::Moh::Haematology.new.report_indicator
        when 'blood bank'
          Reports::Moh::BloodBank.new.report_indicator
        when 'biochemistry'
          Reports::Moh::Biochemistry.new.report_indicator
        when 'parasitology'
          Reports::Moh::Parasitology.new.report_indicator
        when 'microbiology'
          Reports::Moh::Microbiology.new.report_indicator
        when 'serology'
          Reports::Moh::Serology.new.report_indicator
        when 'tb report', 'tb'
          Reports::Moh::TbReport.new.report_indicator
        else
          []
        end
      end

      def generate_haematology_report(year, lab_location_id = nil, regenerate: false)
        generate(Reports::Moh::Haematology, year, lab_location_id, regenerate)
      end

      def generate_blood_bank_report(year, lab_location_id = nil, regenerate: false)
        generate(Reports::Moh::BloodBank, year, lab_location_id, regenerate)
      end

      def generate_biochemistry_report(year, lab_location_id = nil, regenerate: false)
        generate(Reports::Moh::Biochemistry, year, lab_location_id, regenerate)
      end

      def generate_parasitology_report(year, lab_location_id = nil, regenerate: false)
        generate(Reports::Moh::Parasitology, year, lab_location_id, regenerate)
      end

      def generate_microbiology_report(year, lab_location_id = nil, regenerate: false)
        generate(Reports::Moh::Microbiology, year, lab_location_id, regenerate)
      end

      def generate_serology_report(year, lab_location_id = nil, regenerate: false)
        generate(Reports::Moh::Serology, year, lab_location_id, regenerate)
      end

      def generate_tb_report(year, lab_location_id = nil, regenerate: false)
        generate(Reports::Moh::TbReport, year, lab_location_id, regenerate)
      end

      private

      def generate(report_class, year, lab_location_id, regenerate)
        report = report_class.new
        report.year = year
        report.lab_location_id = lab_location_id
        report.regenerate = regenerate
        report.generate_report
      end
    end
  end
end
