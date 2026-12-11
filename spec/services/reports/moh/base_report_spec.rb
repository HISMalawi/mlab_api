# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Reports::Moh::BaseReport do
  subject(:report) do
    Class.new(described_class) { attr_accessor :year }.new.tap { |r| r.year = '2026' }
  end

  describe '#year_range' do
    # A range on the column can use its index; YEAR(column) = 2026 cannot
    it 'restricts a column to the report year as a range' do
      expect(report.send(:year_range, 't.created_date'))
        .to eq("(t.created_date >= '2026-01-01' AND t.created_date < '2027-01-01')")
    end

    it 'refuses a year that is not a number' do
      report.year = "2026' OR 1=1 --"

      expect { report.send(:year_range, 't.created_date') }.to raise_error(ArgumentError)
    end
  end

  describe '#numeric_value' do
    def value_of(result)
      sql = report.send(:numeric_value, ActiveRecord::Base.connection.quote(result))
      ActiveRecord::Base.connection.select_value("SELECT #{sql}")&.to_d
    end

    # Hb results carry flags around the reading: "7.9 -" and "-7.9" are both 7.9
    it 'reads the number in a result, ignoring flags around it' do
      expect(value_of('7.9')).to eq(7.9)
      expect(value_of('7.9 -')).to eq(7.9)
      expect(value_of('-7.9')).to eq(7.9)
      expect(value_of(' 10 ')).to eq(10)
    end

    # MySQL compares "NaN" as 0, which counted it as Hb <= 6
    it 'has no number for text without one' do
      expect(value_of('NaN')).to be_nil
      expect(value_of('see comment')).to be_nil
    end
  end
end
