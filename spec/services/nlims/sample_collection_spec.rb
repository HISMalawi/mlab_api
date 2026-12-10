# frozen_string_literal: true

require 'rails_helper'

# An order pulled from NLIMS shows when and by whom its sample was collected
# (MaHIS: when its label was printed), not when it was ordered.
RSpec.describe Nlims::RemoteService do
  subject(:service) { described_class.allocate }

  let(:collection) do
    { 'status' => 'specimen_collected', 'timestamp' => '2026-12-10T14:12:26.000+02:00',
      'updated_by' => { 'first_name' => 'Grace', 'last_name' => 'Phiri' } }
  end
  let(:order_data) do
    ActionController::Parameters.new(
      date_created: '2026-12-10T14:12:10.000+02:00',
      drawn_by: { name: 'Order Creator' },
      status_trail: [{ 'status' => 'specimen_not_collected', 'timestamp' => '2026-12-10T14:12:10.000+02:00' },
                     collection]
    )
  end

  it 'takes the collection entry of the order status trail' do
    expect(service.send(:sample_collection, order_data)['timestamp']).to eq('2026-12-10T14:12:26.000+02:00')
    expect(service.send(:collector_name, order_data)).to eq('Grace Phiri')
  end

  it 'falls back to drawn_by for orders without one' do
    data = { date_created: '2026-12-10', drawn_by: { name: 'Order Creator' }, status_trail: [] }

    expect(service.send(:sample_collection, data)).to be_nil
    expect(service.send(:collector_name, data)).to eq('Order Creator')
  end
end
