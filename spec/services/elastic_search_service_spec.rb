# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ElasticSearchService do
  subject(:service) { described_class.new }

  let(:client) { instance_double(Elasticsearch::Client) }
  let(:queries) { [] }

  def hits(*test_ids)
    { 'hits' => { 'hits' => test_ids.map { |id| { '_source' => { 'test_id' => id } } } } }
  end

  before do
    service.instance_variable_set(:@elasticsearch, client)
    allow(client).to receive(:search) do |params|
      queries << params[:body][:query]
      responses.shift
    end
    allow(Tests::SearchQuery).to receive(:high_accuracy?).and_return(high_accuracy)
  end

  def clause_types(query)
    query[:bool][:should].map { |clause| clause.keys.first }
  end

  describe '#search with high accuracy' do
    let(:high_accuracy) { true }
    let(:responses) { [hits(3, 2)] }

    it 'only asks for exact matches when there are some' do
      expect(service.search('Joyce  Kilembe', [])).to eq([3, 2])
      expect(queries.size).to eq(1)
      expect(queries.first[:bool][:should].first)
        .to eq(match: { patient_name: { query: 'Joyce Kilembe', operator: 'and' } })
    end

    it 'also matches the test type name' do
      service.search('Full Blood', [])
      expect(queries.first[:bool][:should])
        .to include(match: { test_name: { query: 'Full Blood', operator: 'and' } })
    end

    it 'never uses sounds-like matching nor a score threshold' do
      service.search('Joyce', [])
      expect(queries.to_s).not_to include('soundex')
      expect(client).to have_received(:search).with(hash_including(body: hash_not_including(:min_score)))
    end

    context 'when nothing matches exactly' do
      let(:responses) { [hits, hits(9)] }

      it 'falls back to a spelling tolerant match' do
        expect(service.search('Jyce Kilembe', [])).to eq([9])
        expect(queries.last[:bool][:should].first[:match][:patient_name])
          .to include(fuzziness: 'AUTO', prefix_length: 1, operator: 'and')
      end
    end

    it 'restricts the facility sections' do
      service.search('Joyce', ['OPD'])
      expect(queries.first[:bool][:filter]).to eq(terms: { 'location.keyword' => ['OPD'] })
    end

    it 'finds nothing when there is nothing to search for' do
      expect(service.search('   ', [])).to eq([])
      expect(client).not_to have_received(:search)
    end
  end

  describe '#search without high accuracy' do
    let(:high_accuracy) { false }
    let(:responses) { [hits(1)] }

    it 'returns exact, spelling tolerant and sounds-like matches together' do
      service.search('Joyce Kilembe', [])
      expect(queries.size).to eq(1)
      expect(queries.first.to_s).to include('fuzziness', 'patient_name_soundex')
    end

    it 'matches the soundex of a single word on the first and last name' do
      service.search('Joyce', [])
      expect(queries.first.to_s).to include('first_name_soundex', 'last_name_soundex')
    end
  end
end
