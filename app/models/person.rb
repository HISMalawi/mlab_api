# frozen_string_literal: true

require 'bantu_soundex'

# person model
class Person < VoidableRecord
  after_create :set_soundex
  after_update :refresh_soundex, if: :name_updated?
  after_commit :reindex_tests, on: :update, if: :name_updated?

  # People whose name has every one of the words, in any order, as it is written (case and accent insensitive).
  def self.matching_exact_names(words)
    return none if words.empty?

    words.inject(all) do |people, word|
      people.where('people.first_name = :word OR people.middle_name = :word OR people.last_name = :word', word:)
    end
  end

  # People whose first or last name sounds like every one of the words.
  def self.matching_similar_names(words)
    return none if words.empty?

    words.inject(all) do |people, word|
      people.where('people.first_name_soundex = :soundex OR people.last_name_soundex = :soundex', soundex: word.soundex)
    end
  end

  # Ids of the people whose name has a close spelling of every one of the words. Same tolerance as the
  # Elasticsearch search: the first letter has to be right, then one mistake in a word of 3 to 5 letters and two
  # mistakes in a longer one. The first letter narrows the people down in the database, the spelling is then
  # compared on those.
  def self.close_name_ids(words)
    return [] if words.empty?

    words = words.map(&:downcase)
    candidates = words.inject(all) do |people, word|
      prefix = "#{sanitize_sql_like(word[0])}%"
      people.where('people.first_name LIKE :prefix OR people.middle_name LIKE :prefix OR people.last_name LIKE :prefix',
                   prefix:)
    end
    candidates.pluck(:id, :first_name, :middle_name, :last_name).filter_map do |id, *names|
      name_words = names.compact.flat_map { |name| name.downcase.split(/[^[:alnum:]'’]+/) }
      id if words.all? { |word| name_words.any? { |name_word| close_spelling?(word, name_word) } }
    end
  end

  def self.close_spelling?(word, name)
    return false unless word[0] == name[0]

    allowed_mistakes = case word.length
                       when 0..2 then 0
                       when 3..5 then 1
                       else 2
                       end
    DidYouMean::Levenshtein.distance(word, name) <= allowed_mistakes
  end

  def self.search(search_term)
    search_term = search_term.gsub(/\s+/, '')
    where("CONCAT(first_name, middle_name, last_name) LIKE '%#{search_term}%'
      OR CONCAT(last_name, middle_name, first_name) LIKE '%#{search_term}%'")
  end

  def self.search_by_name_and_gender(first_name, last_name, gender)
    where(first_name_soundex: first_name.soundex, last_name_soundex: last_name.soundex, sex: gender)
  end

  def fullname
    return "#{first_name} #{middle_name} #{last_name}" if middle_name.present?

    "#{first_name} #{last_name}"
  end

  def self.search_by_first_name(name)
    where('first_name LIKE ?', sanitize_name_like(name)).select('distinct first_name').limit(10).map(&:first_name)
  end

  def self.search_by_last_name(name)
    where('last_name LIKE ?', sanitize_name_like(name)).select('distinct last_name').limit(10).map(&:last_name)
  end

  def self.sanitize_name_like(name)
    "#{ActiveRecord::Base.sanitize_sql_like(name)}%"
  end

  private

  def name_updated?
    saved_change_to_first_name? || saved_change_to_middle_name? || saved_change_to_last_name?
  end

  # The soundex columns are what the native search matches on, they have to follow the name when it is corrected.
  def refresh_soundex
    update_columns(first_name_soundex: first_name.to_s.soundex, last_name_soundex: last_name.to_s.soundex)
  end

  # The search index holds the patient name, so the tests of a corrected name have to be indexed again.
  def reindex_tests
    test_ids = Test.joins(order: { encounter: :client }).where(clients: { person_id: id }).ids
    UpdateElasticsearchIndexJob.perform_async(test_ids) if test_ids.any?
  rescue StandardError => e
    Rails.logger.error("Error updating elasticsearch #{e.message}")
  end

  def set_soundex
    update!(
      first_name_soundex: first_name.soundex,
      last_name_soundex: last_name.soundex
    )
  end
end
