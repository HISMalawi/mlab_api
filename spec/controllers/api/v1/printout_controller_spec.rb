# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Api::V1::PrintoutController, type: :controller do
  let(:user) { create(:user) }
  let(:order) { create(:order) }
  let(:test_ids) { [create(:test, order: order).id] }
  let(:printer) { create(:printer, name: 'Test Thermal 80mm', printer_type: 'thermal_80mm', ip_address: '192.168.1.100', port: 9100) }

  before do
    allow(controller).to receive(:authorize_request).and_return(true)
    allow(User).to receive(:current).and_return(user)
  end

  describe 'POST #print_thermal_report' do
    context 'with valid parameters' do
      it 'returns success when thermal printing succeeds' do
        allow(PrintoutService).to receive(:print_thermal_report).and_return('EPL_LABEL_DATA')
        allow(PrintoutService).to receive(:send_to_thermal_printer).and_return(true)

        post :print_thermal_report, params: {
          printer_name: printer.name,
          order_id: order.id,
          test_ids: test_ids,
          print_format: 'thermal_80mm',
          is_cross_match: true
        }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['printed']).to be true
        expect(json['message']).to eq('Thermal label printed successfully')
      end

      it 'returns error when thermal printing fails' do
        allow(PrintoutService).to receive(:print_thermal_report).and_return('EPL_LABEL_DATA')
        allow(PrintoutService).to receive(:send_to_thermal_printer).and_return(false)

        post :print_thermal_report, params: {
          printer_name: printer.name,
          order_id: order.id,
          test_ids: test_ids,
          print_format: 'thermal_80mm'
        }

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['printed']).to be false
        expect(json['message']).to eq('Failed to print thermal label')
      end
    end

    context 'with blood transfusion flag' do
      it 'uses blood transfusion label generation' do
        allow(PrintoutService).to receive(:print_blood_transfusion_label).and_return('EPL_LABEL_DATA')
        allow(PrintoutService).to receive(:send_to_thermal_printer).and_return(true)

        post :print_thermal_report, params: {
          printer_name: printer.name,
          order_id: order.id,
          test_ids: test_ids,
          print_format: 'thermal_80mm',
          is_blood_transfusion: true
        }

        expect(response).to have_http_status(:ok)
      end
    end

    context 'with non-thermal printer' do
      let(:laser_printer) { create(:printer, name: 'Laser Printer', printer_type: 'laser') }

      it 'returns error' do
        post :print_thermal_report, params: {
          printer_name: laser_printer.name,
          order_id: order.id,
          test_ids: test_ids
        }

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['error']).to eq('Printer is not a thermal printer')
      end
    end
  end

  describe 'GET #preview_thermal_report' do
    it 'returns EPL label as plain text' do
      allow(PrintoutService).to receive(:print_thermal_report).and_return('EPL_LABEL_DATA')

      get :preview_thermal_report, params: {
        order_id: order.id,
        test_ids: test_ids,
        print_format: 'thermal_80mm',
        is_cross_match: true
      }

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to eq('text/plain; charset=utf-8')
      expect(response.body).to eq('EPL_LABEL_DATA')
    end
  end

  describe 'GET #thermal_slip' do
    let(:slip_order) { instance_double(Order) }

    it 'requires an order id' do
      get :thermal_slip

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['error']).to eq('Order ID is required')
    end

    it 'returns the slip content as JSON for device printing' do
      allow(Order).to receive(:find).with('42').and_return(slip_order)
      allow(EscposPrintService).to receive(:slip_data)
        .with([slip_order], %w[7 8], is_cross_match: true)
        .and_return({ title: 'CROSSMATCH RESULT', crossmatch: { donor_unit_number: 'DU-1' } })

      get :thermal_slip, params: { order_id: 42, test_ids: '["7","8"]', is_cross_match: 'true' }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['title']).to eq('CROSSMATCH RESULT')
      expect(json.dig('crossmatch', 'donor_unit_number')).to eq('DU-1')
    end

    it 'covers every order of the visit when encounter_id is given (print all tests)' do
      first_order = instance_double(Order)
      second_order = instance_double(Order)
      relation = double(order: double(to_a: [first_order, second_order]))
      allow(Order).to receive(:where).with(encounter_id: '5').and_return(relation)
      allow(EscposPrintService).to receive(:slip_data)
        .with([first_order, second_order], [], is_cross_match: false)
        .and_return({ title: 'LABORATORY RESULT', orders: [{}, {}] })

      get :thermal_slip, params: { order_id: 42, encounter_id: 5 }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['orders'].size).to eq(2)
    end

    it 'returns not found when the encounter has no orders' do
      allow(Order).to receive(:where).with(encounter_id: '5').and_return(double(order: double(to_a: [])))

      get :thermal_slip, params: { encounter_id: 5 }

      expect(response).to have_http_status(:not_found)
    end

    it 'treats is_cross_match=false as a normal lab result' do
      allow(Order).to receive(:find).with('42').and_return(slip_order)
      allow(EscposPrintService).to receive(:slip_data)
        .with([slip_order], [], is_cross_match: false).and_return({ title: 'LABORATORY RESULT' })

      get :thermal_slip, params: { order_id: 42, is_cross_match: 'false' }

      expect(JSON.parse(response.body)['title']).to eq('LABORATORY RESULT')
    end
  end
end