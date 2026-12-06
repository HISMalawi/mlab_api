# frozen_string_literal: true

# Rebuilds the saved MOH reports of the current report years every night (see config/schedule.yml), so the reports
# served during the day are at most a day old and users rarely wait for a report to be built.
class MohReportJob
  include Sidekiq::Job

  REPORTS = {
    'moh_haematology' => :generate_haematology_report,
    'moh_blood_bank' => :generate_blood_bank_report,
    'moh_biochemistry' => :generate_biochemistry_report,
    'moh_serology' => :generate_serology_report,
    'moh_microbiology' => :generate_microbiology_report,
    'moh_parasitology' => :generate_parasitology_report,
    'tb-report' => :generate_tb_report
  }.freeze

  def perform
    Reports::Moh::ReportUtils.report_years.reverse.first(2).each do |year|
      REPORTS.each do |name, generator|
        lab_location_ids(name, year).each do |lab_location_id|
          Reports::MohService.public_send(generator, year, lab_location_id, regenerate: true)
        rescue StandardError => e
          Rails.logger.error("MohReportJob: #{name} #{year} lab location #{lab_location_id || 'All'} failed: #{e.message}")
        end
      end
    end
  end

  private

  # The facility-wide report (nil) plus every lab location this report has been generated for
  def lab_location_ids(name, year)
    location_ids = Report.where(year: year.to_s).distinct.pluck(:name).filter_map do |saved_name|
      saved_name[/\A#{Regexp.escape(name)}_location_(\d+)\z/, 1]&.to_i
    end
    [nil] + location_ids.uniq.sort
  end
end
