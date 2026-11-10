# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Tests::SearchQuery do
  describe '.name_tokens' do
    it 'splits the words typed and drops punctuation' do
      expect(described_class.name_tokens("  Banda,   Mary-Ann O'Brien. ")).to eq(%w[Banda Mary-Ann O'Brien])
    end

    it 'is empty when there is nothing to search for' do
      expect(described_class.name_tokens(nil)).to be_empty
      expect(described_class.name_tokens('!!! ,')).to be_empty
    end
  end

  describe '.identifier?' do
    it 'is true for a single word with a digit' do
      expect(described_class.identifier?('CP2600013334')).to be(true)
      expect(described_class.identifier?('13334')).to be(true)
    end

    it 'is false for names and for several words' do
      expect(described_class.identifier?('Joyce')).to be(false)
      expect(described_class.identifier?('Ward 3')).to be(false)
      expect(described_class.identifier?('')).to be(false)
    end
  end

  describe '.high_accuracy?' do
    let(:user) { instance_double(User, id: 42) }

    before { allow(User).to receive(:current).and_return(user) }

    def preference(value)
      instance_double(UserPreference, value:)
    end

    it 'is on when the user has no preference saved' do
      allow(UserPreference).to receive(:find_by).and_return(nil)
      expect(described_class.high_accuracy?).to be(true)
    end

    it 'follows the preference of the user' do
      allow(UserPreference).to receive(:find_by)
        .with(name: 'elasticsearch_enable_high_accuracy', creator: 42).and_return(preference('false'))
      expect(described_class.high_accuracy?).to be(false)
      allow(UserPreference).to receive(:find_by).and_return(preference('true'))
      expect(described_class.high_accuracy?).to be(true)
    end
  end
end
