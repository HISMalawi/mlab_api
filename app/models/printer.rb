# frozen_string_literal: true

class Printer < VoidableRecord
  # A4 printers get the PDF patient report, thermal (receipt) printers the 80mm ESC/POS report
  PRINTER_TYPES = %w[a4 thermal].freeze

  validates :name, uniqueness: true, presence: true
  validates :printer_type, inclusion: { in: PRINTER_TYPES }

  def thermal?
    printer_type == 'thermal'
  end
end
