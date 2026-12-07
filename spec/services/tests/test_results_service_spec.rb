# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Tests::TestResultsService do
  describe '.save_results' do
    let(:test_record) { instance_double(Test, update!: true) }
    let(:created_results) { [] }
    let(:indicators) do
      [
        { indicator: 1, value: '12.5', machine_name: 'Sysmex XN-1000' },
        { indicator: 2, value: nil, machine_name: 'Sysmex XN-1000' },
        { indicator: 3, value: 'Positive', machine_name: nil }
      ]
    end

    before do
      allow(TestIndicator).to receive(:find_by_id).and_return(instance_double(TestIndicator))
      allow(Remark).to receive(:find_or_create_by).and_return(instance_double(Remark, update: true))
      allow(TestResult).to receive(:find_by).and_return(nil)
      allow(TestResult).to receive(:create!) { |**attributes| created_results << attributes }
      allow(Test).to receive(:find).with(7).and_return(test_record)
    end

    it 'stores where the machine name came from with each result that has one' do
      described_class.save_results(test_id: 7, indicators:, machine_name_source: 'auto')

      expect(created_results.map { |r| r.slice(:test_indicator_id, :machine_name, :machine_name_source) }).to eq(
        [
          { test_indicator_id: 1, machine_name: 'Sysmex XN-1000', machine_name_source: 'auto' },
          { test_indicator_id: 3, machine_name: nil, machine_name_source: nil }
        ]
      )
    end

    it 'accepts only auto or manual as the source' do
      described_class.save_results(test_id: 7, indicators: indicators.first(1), machine_name_source: ' Manual ')
      described_class.save_results(test_id: 7, indicators: indicators.first(1), machine_name_source: 'machine')
      described_class.save_results(test_id: 7, indicators: indicators.first(1))

      expect(created_results.map { |r| r[:machine_name_source] }).to eq(['manual', nil, nil])
    end

    it 'saves the method of testing on the test when it is sent' do
      described_class.save_results(test_id: 7, indicators: [], method_of_testing: '  ELISA ')

      expect(test_record).to have_received(:update!).with(method_of_testing: 'ELISA')
    end

    it 'clears the method of testing when it is sent blank' do
      described_class.save_results(test_id: 7, indicators: [], method_of_testing: '')

      expect(test_record).to have_received(:update!).with(method_of_testing: nil)
    end

    it 'leaves the method of testing alone when it is not sent' do
      described_class.save_results(test_id: 7, indicators:)

      expect(Test).not_to have_received(:find)
    end
  end
end
