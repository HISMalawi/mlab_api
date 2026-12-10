# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Issuing cross-match blood' do
  describe PostCrossmatchProcessService do
    let(:issued) { instance_double(Status, name: 'issued') }

    before { allow(Status).to receive(:find_by!).with(name: 'issued').and_return(issued) }

    def process(status:, collected_by: 'Nurse Banda')
      test = instance_double(Test, id: 7, status:)
      instance_double(PostCrossmatchProcess, test:, collected_by:)
    end

    it 'moves a verified cross-match to issued when the blood is collected' do
      expect(TestCatalog::TestStatusesService).to receive(:update_test_status) do |test_status, status|
        expect(test_status.test_id).to eq(7)
        expect(status).to be(issued)
      end

      described_class.issue_blood(process(status: 'verified'))
    end

    it 'leaves tests that are not verified, or already issued, alone' do
      expect(TestCatalog::TestStatusesService).not_to receive(:update_test_status)

      described_class.issue_blood(process(status: 'completed'))
      described_class.issue_blood(process(status: 'issued'))
    end

    it 'does not issue without a collector' do
      expect(TestCatalog::TestStatusesService).not_to receive(:update_test_status)

      described_class.issue_blood(process(status: 'verified', collected_by: ''))
    end
  end

  describe Nlims::Sync do
    def trail(status_name)
      instance_double(TestStatus, test_id: 7, status: instance_double(Status, name: status_name))
    end

    it 'sends who collected the blood and when with the issued status' do
      collected_at = Time.zone.parse('2026-12-10 10:30')
      allow(PostCrossmatchProcess).to receive(:find_by).with(test_id: 7)
                                                       .and_return(instance_double(PostCrossmatchProcess,
                                                                                   collected_by: 'Nurse Banda',
                                                                                   collection_date: collected_at))

      expect(described_class.blood_issue_details(trail('issued')))
        .to eq(collected_by: 'Nurse Banda', collection_time: collected_at)
    end

    it 'adds nothing to other statuses' do
      expect(PostCrossmatchProcess).not_to receive(:find_by)
      expect(described_class.blood_issue_details(trail('verified'))).to eq({})
    end
  end
end
