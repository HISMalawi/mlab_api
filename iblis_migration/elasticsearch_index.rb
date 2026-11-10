# frozen_string_literal: true

# Index tests in elasticsearch
last_date = ENV.fetch('INDEX_DAYS', 90).to_i.days.ago.to_date
es = ElasticSearchService.new
abort 'Lost connection to Elasticsearch' unless es.ping

indexed = es.index_tests(Test.where('created_date > ?', last_date))
puts "Indexed #{indexed} tests created after #{last_date}"
