# frozen_string_literal: true

# Update elastic search index job
class UpdateElasticsearchIndexJob
  include Sidekiq::Job

  # With test ids only those tests are indexed, otherwise everything created since the last indexed test is.
  def perform(*test_ids)
    es = ElasticSearchService.new
    test_ids.flatten.present? ? es.index_tests_by_id(test_ids.flatten) : es.update_index
  end
end
