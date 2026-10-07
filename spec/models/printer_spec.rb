# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Printer, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
    it { should validate_presence_of(:printer_type) }
    it { should validate_inclusion_of(:printer_type).in_array(%w[laser thermal_80mm thermal_110mm]) }
  end

  describe 'scopes' do
    let!(:laser) { create(:printer, name: 'Laser', printer_type: 'laser') }
    let!(:thermal_80) { create(:printer, name: 'Thermal 80', printer_type: 'thermal_80mm', paper_width: 80, is_adhesive: true) }
    let!(:thermal_110) { create(:printer, name: 'Thermal 110', printer_type: 'thermal_110mm', paper_width: 110) }

    describe '.thermal_printers' do
      it 'returns only thermal printers' do
        expect(Printer.thermal_printers).to contain_exactly(thermal_80, thermal_110)
      end
    end

    describe '.laser_printers' do
      it 'returns only laser printers' do
        expect(Printer.laser_printers).to contain_exactly(laser)
      end
    end

    describe '#thermal?' do
      it 'returns true for thermal_80mm' do
        expect(thermal_80.thermal?).to be true
      end

      it 'returns true for thermal_110mm' do
        expect(thermal_110.thermal?).to be true
      end

      it 'returns false for laser' do
        expect(laser.thermal?).to be false
      end
    end
  end

  describe 'thermal-specific attributes' do
    let(:thermal_printer) { create(:printer, :thermal_80mm, paper_width: 80, is_adhesive: true, ip_address: '192.168.1.100', port: 9100, location: 'Blood Bank') }

    it 'stores paper_width' do
      expect(thermal_printer.paper_width).to eq(80)
    end

    it 'stores is_adhesive' do
      expect(thermal_printer.is_adhesive).to be true
    end

    it 'stores ip_address' do
      expect(thermal_printer.ip_address).to eq('192.168.1.100')
    end

    it 'stores port' do
      expect(thermal_printer.port).to eq(9100)
    end

    it 'stores location' do
      expect(thermal_printer.location).to eq('Blood Bank')
    end
  end
end