# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Printer do
  it 'is an A4 printer unless set to thermal' do
    expect(described_class.new.printer_type).to eq('a4')
    expect(described_class.new).not_to be_thermal
    expect(described_class.new(printer_type: 'thermal')).to be_thermal
  end

  it 'only accepts the A4 and thermal printer types' do
    printer = described_class.new(name: 'EPSON-TM-T20', printer_type: 'thermal_80mm')

    expect(printer).not_to be_valid
    expect(printer.errors[:printer_type]).to be_present
  end
end
