# frozen_string_literal: true

# Makes the Parasites measure of Urine Microscopy an autocomplete measure and adds its options.
# Applies to every test type carrying the Urine Microscopy code (e.g. Urine Microscopy and Urine Microscopy (Paeds)).
# Options that already exist (ignoring letter case) are skipped.
class AddUrineMicroscopyParasiteOptions < ActiveRecord::Migration[7.0]
  MEASURE_CODE = 'NLIMS_TI_0081_MWI'
  TEST_TYPE_CODE = 'NLIMS_TT_0012_MWI'
  OPTIONS = [
    'No Parasite and Ova Seen',
    'Schistosoma Hematobium Ova Seen',
    'Schistosoma Hematobium Miracidia Seen',
    'Trichomonas Vaginalis Seen',
    'Schistosoma Hematobium and Trichomonas Vaginalis Seen'
  ].freeze
  # Options that were previously saved with a spelling mistake: corrected in place, unless a result already uses it
  MISSPELT_OPTIONS = { 'Trichomonas Vaginalis Seen' => 'Tricomonas Vaginalis Seen' }.freeze

  def up
    measure = TestIndicator.find_by(nlims_code: MEASURE_CODE)
    return say('Parasites measure not found, nothing to do') unless measure

    TestType.where(nlims_code: TEST_TYPE_CODE).find_each do |test_type|
      mapping = TestTypeTestIndicator.find_by(test_types_id: test_type.id, test_indicators_id: measure.id)
      next say("Parasites is not on #{test_type.name}, skipping", true) unless mapping

      make_autocomplete(mapping, test_type)
      OPTIONS.each { |value| add_option(measure, test_type, value) }
    end
  end

  # Only removes the option that was newly introduced, and only while no result uses it.
  # The measure type is left as it is.
  def down
    measure = TestIndicator.find_by(nlims_code: MEASURE_CODE)
    return unless measure

    TestType.where(nlims_code: TEST_TYPE_CODE).find_each do |test_type|
      option = ranges_for(measure, test_type).find_by('LOWER(value) = ?', OPTIONS.last.downcase)
      next if option.nil? || TestResult.where(test_indicator_id: measure.id, value: option.value).exists?

      option.destroy
    end
  end

  private

  def make_autocomplete(mapping, test_type)
    return if mapping.test_indicator_type == 'auto_complete'

    previous_type = mapping.test_indicator_type
    mapping.update!(test_indicator_type: :auto_complete)
    say("Changed Parasites on #{test_type.name} from #{previous_type} to auto_complete", true)
  end

  def ranges_for(measure, test_type)
    TestIndicatorRange.where(test_indicator_id: measure.id, test_type_id: test_type.id)
  end

  def add_option(measure, test_type, value)
    ranges = ranges_for(measure, test_type)
    if ranges.exists?(['LOWER(value) = ?', value.downcase])
      return say("Option '#{value}' already exists on #{test_type.name}, skipping", true)
    end

    misspelt = MISSPELT_OPTIONS[value] && ranges.find_by('LOWER(value) = ?', MISSPELT_OPTIONS[value].downcase)
    if misspelt && !TestResult.where(test_indicator_id: measure.id, value: misspelt.value).exists?
      misspelt.update!(value:, interpretation: value)
      say("Corrected option '#{MISSPELT_OPTIONS[value]}' to '#{value}' on #{test_type.name}", true)
    else
      ranges.create!(value:, interpretation: value, sex: 'Both')
      say("Added option '#{value}' to #{test_type.name}", true)
    end
  end
end
