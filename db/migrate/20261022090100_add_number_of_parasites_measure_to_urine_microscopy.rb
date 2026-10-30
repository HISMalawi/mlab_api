# frozen_string_literal: true

# Adds the "Number of Parasites" measure to Urine Microscopy. Anything that already exists is skipped.
# It is shown on the results page right after Parasites, and only when Parasites is not "No Parasite and Ova Seen".
class AddNumberOfParasitesMeasureToUrineMicroscopy < ActiveRecord::Migration[7.0]
  MEASURE_NAME = 'Number of Parasites'
  MEASURE_CODE = 'NLIMS_TI_0924_MWI'
  TEST_TYPE_CODE = 'NLIMS_TT_0012_MWI'
  TEST_TYPE_NAME = 'Urine Microscopy'

  def up
    test_type = find_test_type
    return say('Urine Microscopy test type not found, nothing to do') unless test_type

    add_to_test_type(find_or_create_measure, test_type)
  end

  # Removes the measure from Urine Microscopy, but only while no result has been recorded for it
  def down
    test_type = find_test_type
    measure = TestIndicator.find_by(nlims_code: MEASURE_CODE)
    return unless test_type && measure
    return if TestResult.where(test_indicator_id: measure.id).exists?

    TestTypeTestIndicator.where(test_types_id: test_type.id, test_indicators_id: measure.id).find_each do |mapping|
      mapping.void('Rolled back migration')
    end
    measure.destroy unless TestTypeTestIndicator.exists?(test_indicators_id: measure.id)
  end

  private

  def find_test_type
    TestType.find_by(nlims_code: TEST_TYPE_CODE, name: TEST_TYPE_NAME)
  end

  # Reuses (and restores, if a previous rollback retired it) the measure carrying the NLIMS code
  def find_or_create_measure
    measure = TestIndicator.unscoped.find_by(nlims_code: MEASURE_CODE)
    if measure.nil?
      say("Created measure '#{MEASURE_NAME}'", true)
      return TestIndicator.create!(name: MEASURE_NAME, preferred_name: MEASURE_NAME, nlims_code: MEASURE_CODE,
                                   description: '')
    end

    if measure.retired.to_i.zero?
      say("Measure '#{MEASURE_NAME}' already exists, skipping", true)
    else
      measure.restore
      say("Restored measure '#{MEASURE_NAME}'", true)
    end
    measure
  end

  def add_to_test_type(measure, test_type)
    mapping = TestTypeTestIndicator.unscoped.find_by(test_types_id: test_type.id, test_indicators_id: measure.id)
    if mapping.nil?
      TestTypeTestIndicator.create!(test_types_id: test_type.id, test_indicators_id: measure.id,
                                    test_indicator_type: :numeric, unit: '', disabled: 0)
      say("Added '#{MEASURE_NAME}' to #{TEST_TYPE_NAME}", true)
    elsif mapping.voided.to_i.zero?
      say("Measure '#{MEASURE_NAME}' is already on #{TEST_TYPE_NAME}, skipping", true)
    else
      mapping.update_columns(voided: 0, voided_by: nil, voided_reason: nil, voided_date: nil)
      say("Restored '#{MEASURE_NAME}' on #{TEST_TYPE_NAME}", true)
    end
  end
end
