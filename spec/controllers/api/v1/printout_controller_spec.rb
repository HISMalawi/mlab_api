# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Api::V1::PrintoutController, type: :controller do
  let(:user) { create(:user) }
  let(:order) { create(:order) }
  let(:test_ids) { [create(:test, order: order).id] }
  let(:printer) { create(:printer, name: 'Test Thermal 80mm', printer_type: 'thermal_80mm', ip_address: '192.168.1.100', port: 9100) }

  before do
    allow(controller).to receive(:authenticate_user!).and_return(true)
    allow(controller).to receive(:current_user).and_return(user)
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
end