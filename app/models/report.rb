# frozen_string_literal: true

#  report model
class Report < VoidableRecord
  validates :name, presence: true

  # A saved MOH report is served for this long before a request rebuilds it. MohReportJob rebuilds the current
  # years' reports every night, and the MOH report pages can force a rebuild ("Regenerate").
  FRESH_FOR = 24.hours
end
