# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Tests::EntrySuggestionsService do
  include ActiveSupport::Testing::TimeHelpers

  let(:suggestions) { { machine_names: ['Erba XL640'], methods: ['Spectrophotometry'] } }

  around do |example|
    cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
    example.run
  ensure
    Rails.cache = cache
  end

  before { allow(described_class).to receive(:lookup).and_return(suggestions) }

  describe '.for_test_type' do
    it 'looks the suggestions of a test type up once while they are cached' do
      2.times { expect(described_class.for_test_type(32)).to eq(suggestions) }
      described_class.for_test_type('32')

      expect(described_class).to have_received(:lookup).once
    end

    it 'keeps the suggestions of each test type apart' do
      described_class.for_test_type(32)
      described_class.for_test_type(15)

      expect(described_class).to have_received(:lookup).twice
    end

    it 'looks them up again once they expire' do
      described_class.for_test_type(32)
      travel(described_class::CACHE_EXPIRY + 1.second) { described_class.for_test_type(32) }

      expect(described_class).to have_received(:lookup).twice
    end
  end

  describe '.expire_for_test' do
    it 'looks the suggestions of the test type of the test up again' do
      allow(Test).to receive(:where).with(id: 7).and_return(double(pick: 32))
      described_class.for_test_type(32)
      described_class.for_test_type(15)

      described_class.expire_for_test(7)
      described_class.for_test_type(32)
      described_class.for_test_type(15)

      expect(described_class).to have_received(:lookup).exactly(3).times
    end
  end
end
