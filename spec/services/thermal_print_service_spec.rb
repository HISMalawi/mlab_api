# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ThermalPrintService do
  let(:order) { create(:order) }
  let(:test_ids) { [create(:test, order: order).id] }
  let(:dimension) { '80mm' }

  describe '.generate_crossmatch_label' do
    it 'generates EPL label output' do
      label_output = ThermalPrintService.generate_crossmatch_label(order, test_ids, dimension)
      expect(label_output).to be_a(String)
      expect(label_output).to include('N')
      expect(label_output).to include('CROSSMATCH RESULT')
      expect(label_output).to include('P1')
    end

    it 'includes patient information' do
      label_output = ThermalPrintService.generate_crossmatch_label(order, test_ids, dimension)
      expect(label_output).to include(order.encounter.client.person.fullname)
      expect(label_output).to include(order.encounter.client.uuid)
    end

    it 'includes accession number' do
      label_output = ThermalPrintService.generate_crossmatch_label(order, test_ids, dimension)
      expect(label_output).to include(order.accession_number)
    end

    it 'includes barcode command' do
      label_output = ThermalPrintService.generate_crossmatch_label(order, test_ids, dimension)
      expect(label_output).to match(/B\d+,\d+,0,'1A'/)
    end
  end

  describe '.generate_blood_transfusion_label' do
    it 'generates EPL label output' do
      label_output = ThermalPrintService.generate_blood_transfusion_label(order, test_ids, dimension)
      expect(label_output).to be_a(String)
      expect(label_output).to include('BLOOD TRANSFUSION TAG')
      expect(label_output).to include('CHECK COMPATIBILITY BEFORE TRANSFUSION')
    end
  end

  describe '.generate_generic_thermal_label' do
    let(:person) { order.encounter.client.person }

    it 'generates EPL label output' do
      label_output = ThermalPrintService.generate_generic_thermal_label(person, order, test_ids, dimension)
      expect(label_output).to be_a(String)
      expect(label_output).to include('Accession:')
      expect(label_output).to include(person.fullname)
    end
  end

  describe '.get_donor_unit_number' do
    it 'returns pack_number from PostCrossmatchProcess' do
      post_crossmatch = create(:post_crossmatch_process, test_id: test_ids.first, pack_number: 'AB12345')
      expect(ThermalPrintService.send(:get_donor_unit_number, test_ids)).to eq('AB12345')
    end

    it 'returns nil when no PostCrossmatchProcess exists' do
      expect(ThermalPrintService.send(:get_donor_unit_number, test_ids)).to be_nil
    end
  end

  describe '.get_expiry_date' do
    it 'returns formatted expiry_date from PostCrossmatchProcess' do
      expiry = Time.now + 35.days
      post_crossmatch = create(:post_crossmatch_process, test_id: test_ids.first, expiry_date: expiry)
      expect(ThermalPrintService.send(:get_expiry_date, test_ids)).to eq(expiry.strftime('%d-%b-%Y'))
    end

    it 'returns nil when no PostCrossmatchProcess exists' do
      expect(ThermalPrintService.send(:get_expiry_date, test_ids)).to be_nil
    end
  end

  describe '.get_compatibility_status' do
    it 'returns transfusion_outcome from PostCrossmatchProcess' do
      post_crossmatch = create(:post_crossmatch_process, test_id: test_ids.first, transfusion_outcome: 'Compatible')
      expect(ThermalPrintService.send(:get_compatibility_status, test_ids)).to eq('Compatible')
    end
  end
end