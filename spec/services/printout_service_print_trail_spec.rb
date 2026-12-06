# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PrintoutService do
  describe '.track_order_prints' do
    before { allow(ClientOrderPrintTrail).to receive(:create!) }

    it 'records the printer the orders were printed on' do
      described_class.track_order_prints([11, 12], 'EPSON-TM-T20')

      expect(ClientOrderPrintTrail).to have_received(:create!).with(order_id: 11, printer_name: 'EPSON-TM-T20')
      expect(ClientOrderPrintTrail).to have_received(:create!).with(order_id: 12, printer_name: 'EPSON-TM-T20')
    end

    it 'records no printer for downloaded labels' do
      described_class.track_order_prints([11])

      expect(ClientOrderPrintTrail).to have_received(:create!).with(order_id: 11, printer_name: nil)
    end
  end

  describe '.last_used_printers' do
    let(:user) { instance_double(User, id: 7) }

    # The trails only need their printer and creator here, not real orders and users
    around do |example|
      connection = ActiveRecord::Base.connection
      connection.execute('SET FOREIGN_KEY_CHECKS = 0')
      example.run
    ensure
      connection.execute('SET FOREIGN_KEY_CHECKS = 1')
    end

    before do
      Printer.create!(name: 'HP-Lab', printer_type: 'a4')
      Printer.create!(name: 'HP-Reception', printer_type: 'a4')
      Printer.create!(name: 'EPSON-TM-T20', printer_type: 'thermal')
      Printer.create!(name: 'Removed', printer_type: 'a4').update_columns(voided: 1)
    end

    def printed(printer_name, creator: 7)
      ClientOrderPrintTrail.insert({ order_id: 1, creator:, printer_name:, voided: 0, created_date: Time.current })
    end

    it 'offers the printer type printed on last and the last printer of each type' do
      printed 'HP-Lab'
      printed 'HP-Reception'
      printed 'EPSON-TM-T20'
      printed 'HP-Lab', creator: 8
      printed 'Removed'
      printed nil

      expect(described_class.last_used_printers(user))
        .to eq(printer_type: 'thermal', a4: 'HP-Reception', thermal: 'EPSON-TM-T20')
    end

    it 'offers nothing to users who have not printed on a printer yet' do
      printed 'HP-Lab', creator: 8

      expect(described_class.last_used_printers(user)).to eq(printer_type: nil, a4: nil, thermal: nil)
    end
  end
end
