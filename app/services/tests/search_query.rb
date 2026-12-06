# frozen_string_literal: true

module Tests
  # Shared interpretation of the free text typed in the tests search box, used by both the
  # Elasticsearch and the native (database) search so that they behave the same way.
  module SearchQuery
    HIGH_ACCURACY_PREFERENCE = 'elasticsearch_enable_high_accuracy'

    module_function

    def normalize(query)
      query.to_s.squish
    end

    # Words of a patient name, in the order typed. Punctuation such as commas is dropped.
    def name_tokens(query)
      normalize(query).scan(/[[:alnum:]][[:alnum:]'’-]*/)
    end

    # Accession and tracking numbers are a single word containing a digit.
    def identifier?(query)
      query = normalize(query)
      query.present? && query.exclude?(' ') && query.match?(/\d/)
    end

    # High accuracy is the default, a user only gets the loose matching when they have switched it off.
    def high_accuracy?
      preference = UserPreference.find_by(name: HIGH_ACCURACY_PREFERENCE, creator: User.current&.id)
      preference&.value != 'false'
    end
  end
end
