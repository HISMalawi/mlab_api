# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Person do
  describe '.close_spelling?' do
    it 'allows one mistake in a word of 3 to 5 letters and two in a longer one' do
      expect(described_class.close_spelling?('zgowe', 'zgiwe')).to be(true)
      expect(described_class.close_spelling?('zgowe', 'zgiwa')).to be(false)
      expect(described_class.close_spelling?('munkhondia', 'mnkhondia')).to be(true)
      expect(described_class.close_spelling?('munkhondia', 'mnkhndia')).to be(true)
      expect(described_class.close_spelling?('munkhondia', 'mnkhnda')).to be(false)
    end

    it 'does not allow a mistake in short words nor in the first letter' do
      expect(described_class.close_spelling?('jo', 'ja')).to be(false)
      expect(described_class.close_spelling?('nobody', 'hobody')).to be(false)
    end
  end
end
