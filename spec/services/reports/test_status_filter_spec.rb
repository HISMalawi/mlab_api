# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Reports::TestStatusFilter do
  def statuses_with_ids(ids)
    relation = double(pluck: ids)
    allow(Status).to receive(:where).with(name: %w[completed verified issued]).and_return(double(order: relation))
  end

  # An issued cross-match was verified first: reports count it with the verified tests
  it 'counts completed, verified and issued tests as done' do
    statuses_with_ids([4, 5, 12])

    expect(described_class.done_ids).to eq('(4, 5, 12)')
  end

  it 'falls back to the seeded completed and verified ids' do
    statuses_with_ids([])

    expect(described_class.done_ids).to eq('(4, 5)')
  end
end
