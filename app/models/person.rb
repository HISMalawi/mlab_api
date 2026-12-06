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
  # mistakes in a longer one. The spellings close to each word are looked for among the distinct names that
  # start with the same letter (a small scan of the name indexes), the people are then found by those names.
  def self.close_name_ids(words)
    return [] if words.empty?

    spellings = words.map { |word| close_spellings(word.downcase) }
    return [] if spellings.any?(&:empty?)

    spellings.inject(all) do |people, names|
      people.where('people.first_name IN (:names) OR people.middle_name IN (:names) OR people.last_name IN (:names)',
                   names:)
    end.ids
  end

  # The distinct first, middle and last names that are a close spelling of the word.
  def self.close_spellings(word)
    length = word.length
    names = %w[first_name middle_name last_name].flat_map do |column|
      unscoped.where("#{column} LIKE ?", "#{sanitize_sql_like(word[0])}%")
              .where("CHAR_LENGTH(#{column}) BETWEEN ? AND ?", length - allowed_mistakes(word), length + allowed_mistakes(word))
              .distinct.pluck(column)
    end
    names.map(&:downcase).uniq.select { |name| close_spelling?(word, name) }
  end

  def self.close_spelling?(word, name)
    return false unless word[0] == name[0]

    DidYouMean::Levenshtein.distance(word, name) <= allowed_mistakes(word)
  end

  def self.allowed_mistakes(word)
    case word.length
    when 0..2 then 0
    when 3..5 then 1
    else 2
    end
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
