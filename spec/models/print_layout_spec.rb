# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PrintLayout, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
    it { should validate_presence_of(:layout_type) }
    it { should validate_inclusion_of(:layout_type).in_array(%w[a4 thermal_80mm thermal_110mm]) }
  end

  describe 'scopes' do
    let!(:a4_layout) { create(:print_layout, name: 'A4 Layout', layout_type: 'a4', is_default: true) }
    let!(:thermal_80mm_layout) { create(:print_layout, name: 'Thermal 80mm', layout_type: 'thermal_80mm', is_default: true) }
    let!(:thermal_110mm_layout) { create(:print_layout, name: 'Thermal 110mm', layout_type: 'thermal_110mm') }
    let!(:crossmatch_layout) { create(:print_layout, name: 'Crossmatch', layout_type: 'thermal_80mm', target_test_type: 'Cross-match') }

    describe '.default_for_layout_type' do
      it 'returns default layout for given type' do
        expect(PrintLayout.default_for_layout_type('a4')).to eq(a4_layout)
        expect(PrintLayout.default_for_layout_type('thermal_80mm')).to eq(thermal_80mm_layout)
      end

      it 'returns nil when no default exists' do
        expect(PrintLayout.default_for_layout_type('thermal_110mm')).to be_nil
      end
    end

    describe '.for_test_type' do
      it 'returns layouts for specific test type' do
        expect(PrintLayout.for_test_type('Cross-match')).to include(crossmatch_layout)
      end

      it 'does not return layouts for other test types' do
        expect(PrintLayout.for_test_type('Other')).not_to include(crossmatch_layout)
      end
    end
  end

  describe 'template_config JSON parsing' do
    let(:layout) { create(:print_layout, template_config: config.to_json) }

    context 'with valid JSON config' do
      let(:config) { { header: 'TEST', fields: ['patient_name', 'patient_id'], barcode: true } }

      it 'stores config as JSON string' do
        expect(layout.template_config).to be_a(String)
        parsed = JSON.parse(layout.template_config)
        expect(parsed['header']).to eq('TEST')
        expect(parsed['fields']).to eq(['patient_name', 'patient_id'])
        expect(parsed['barcode']).to be true
      end
    end

    context 'with invalid JSON' do
      let(:layout) { build(:print_layout, template_config: 'invalid json') }

      it 'is still valid at model level' do
        expect(layout).to be_valid
      end
    end
  end
end