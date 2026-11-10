# frozen_string_literal: true

require 'elasticsearch'
require 'bantu_soundex'

# ElasticSearchService module
class ElasticSearchService
  MAX_RESULTS = 10_000
  BATCH_SIZE = 1000

  def initialize
    @elasticsearch = Elasticsearch::Client.new
    @index_name = 'tests'
  end

  def ping
    @elasticsearch.ping
  end

  def index_body(test)
    person = test&.order&.encounter&.client&.person
    {
      test_id: test.id,
      patient_name: person&.fullname,
      patient_name_soundex: "#{person&.first_name_soundex}#{person&.last_name_soundex}",
      first_name: person&.first_name,
      last_name: person&.last_name,
      first_name_soundex: person&.first_name_soundex,
      last_name_soundex: person&.last_name_soundex,
      accession_number: test&.order&.accession_number,
      tracking_number: test&.order&.tracking_number,
      test_name: test&.test_type&.name,
      location: test&.order&.encounter&.facility_section&.name,
      test_status: status_name(test&.status_id),
      order_status: status_name(test&.order&.status_id),
      test_time_created: test&.created_date
    }
  end

  def index_test(test)
    @elasticsearch.index(
      index: @index_name,
      id: test.id,
      body: index_body(test)
    )
    puts "Indexing record---> tracking_number: #{test&.order&.tracking_number}  Accession number: #{test&.accession_number} current date: #{test.created_date.to_date}"
  rescue StandardError => e
    puts e.message
  end

  # Index many tests using the bulk API. Unlike indexing one test at a time, a failure is reported
  # instead of silently leaving tests out of the index.
  def index_tests(tests)
    indexed = 0
    tests.includes(*index_associations).find_in_batches(batch_size: BATCH_SIZE) do |batch|
      indexed += bulk_index(batch)
      puts "Indexed #{indexed} tests (up to test id #{batch.last.id})"
    end
    indexed
  end

  # Index the tests with the given ids, used to keep the index in step with the database.
  def index_tests_by_id(test_ids)
    index_tests(Test.where(id: test_ids))
  end

  # Index the tests created since the most recently indexed one. Anything already indexed in that
  # window is simply overwritten, so a test that was committed late is never left out.
  def update_index
    latest = latest_indexed_time
    return puts('Nothing indexed yet, run iblis_migration/elasticsearch_index.rb first') if latest.nil?

    index_tests(Test.where('created_date >= ?', latest - 1.day))
  rescue StandardError => e
    puts e.message
  end

  # Returns the ids of tests matching what was typed in the search box. Tests are matched by patient
  # name, test type name or facility section, accession and tracking numbers are looked up in the database.
  #
  # With high accuracy (the default) the name has to be matched exactly, a spelling tolerant match is
  # only used when nothing matches exactly. Without it, exact, spelling tolerant and sounds-like
  # matches are all returned together.
  def search(q, facility_sections = [])
    q = Tests::SearchQuery.normalize(q)
    tokens = Tests::SearchQuery.name_tokens(q)
    return [] if tokens.empty?

    if Tests::SearchQuery.high_accuracy?
      ids = run_search(exact_clauses(q, tokens), facility_sections)
      ids = run_search(tolerant_clauses(tokens), facility_sections) if ids.empty?
      ids
    else
      run_search(exact_clauses(q, tokens) + tolerant_clauses(tokens) + soundex_clauses(tokens), facility_sections)
    end
  end

  private

  def status_name(status_id)
    @status_names ||= Status.pluck(:id, :name).to_h
    @status_names[status_id]
  end

  def index_associations
    [:test_type, { order: [{ encounter: [:facility_section, { client: :person }] }] }]
  end

  def bulk_index(tests)
    body = tests.flat_map do |test|
      [{ index: { _index: @index_name, _id: test.id } }, index_body(test)]
    end
    response = @elasticsearch.bulk(body:)
    failed = response['items'].select { |item| item['index']['error'] }
    puts "Failed to index #{failed.size} tests: #{failed.first(3).map { |f| f['index'] }}" if failed.any?
    tests.size - failed.size
  end

  def latest_indexed_time
    hits = @elasticsearch.search(
      index: @index_name, size: 1, body: { sort: [{ test_time_created: 'desc' }], _source: ['test_time_created'] }
    )['hits']['hits']
    time = hits.first&.dig('_source', 'test_time_created')
    time && Time.zone.parse(time)
  end

  # Every word typed has to be in the patient name or in the test type name, whatever the order. A facility
  # section is matched on its full name.
  def exact_clauses(query, tokens)
    [
      { match: { patient_name: { query: tokens.join(' '), operator: 'and' } } },
      { match: { test_name: { query: tokens.join(' '), operator: 'and' } } },
      { term: { 'location.keyword': { value: query, case_insensitive: true } } }
    ]
  end

  # Every word typed has to be close to a word in the patient name or the test type name, the first letter has
  # to be right.
  def tolerant_clauses(tokens)
    %i[patient_name test_name].map do |field|
      { match: { field => { query: tokens.join(' '), operator: 'and', fuzziness: 'AUTO', prefix_length: 1 } } }
    end
  end

  def soundex_clauses(tokens)
    first = tokens.first.soundex
    last = tokens.last.soundex
    return [{ match: { first_name_soundex: first } }, { match: { last_name_soundex: first } }] if tokens.size == 1

    [{ match: { patient_name_soundex: "#{first}#{last}" } }, { match: { patient_name_soundex: "#{last}#{first}" } }]
  end

  def run_search(clauses, facility_sections)
    query = { bool: { should: clauses, minimum_should_match: 1 } }
    query[:bool][:filter] = { terms: { 'location.keyword' => facility_sections } } if facility_sections.present?
    response = @elasticsearch.search(
      index: @index_name,
      body: { size: MAX_RESULTS, track_total_hits: false, sort: [{ test_id: 'desc' }], _source: ['test_id'], query: }
    )
    response['hits']['hits'].map { |hit| hit['_source']['test_id'] }
  end
end
