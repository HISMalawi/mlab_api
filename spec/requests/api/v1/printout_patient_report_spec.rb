# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'POST /api/v1/printout/patient_report', type: :request do
  let(:params) { { printer_name: 'EPSON-TM-T20', order_ids: '[11]', client_id: '913072' } }

  before do
    allow_any_instance_of(Api::V1::PrintoutController).to receive(:authorize_request).and_return(true)
    allow(ThermalPrintService).to receive(:print_report).and_return(true)
    allow(PrintoutService).to receive(:print_patient_report).and_return(true)
    allow(Grover).to receive(:new).and_return(instance_double(Grover, to_pdf: 'pdf'))
  end

  def printer(type)
    allow(Printer).to receive(:find_by).with(name: 'EPSON-TM-T20').and_return(Printer.new(printer_type: type))
  end

  it 'prints the receipt layout of the same report on thermal printers' do
    printer('thermal')

    post('/api/v1/printout/patient_report', params:)

    expect(response.parsed_body).to eq('printed' => true)
    expect(ThermalPrintService).to have_received(:print_report)
      .with(a_string_matching(%r{/api/v1/print_reports\?.*client_id=913072.*order_ids=\[11\].*&layout=thermal\z}),
            'EPSON-TM-T20', [11])
    expect(PrintoutService).not_to have_received(:print_patient_report)
  end

  it 'counts every order of the visit as printed when printing for the encounter' do
    printer('thermal')
    allow(Order).to receive(:where).with(encounter_id: '5').and_return(double(pluck: [11, 12]))

    post('/api/v1/printout/patient_report', params: params.merge(encounter_id: '5'))

    expect(ThermalPrintService).to have_received(:print_report).with(anything, 'EPSON-TM-T20', [11, 12])
  end

  it 'prints the A4 report on A4 printers' do
    printer('a4')

    post('/api/v1/printout/patient_report', params:)

    expect(response.parsed_body).to eq('printed' => true)
    expect(PrintoutService).to have_received(:print_patient_report).with('pdf', 'EPSON-TM-T20', 'patient_reports', [11])
    expect(ThermalPrintService).not_to have_received(:print_report)
  end
end
