# frozen_string_literal: true

# A setting of one lab location (name/value). Settings that are not stored are off.
class LabLocationPreference < VoidableRecord
  belongs_to :lab_location

  validates :name, presence: true, uniqueness: { scope: :lab_location_id }

  # Cross-match results can only be entered once the ABO And RhD Blood Grouping results of the same order are in
  CROSS_MATCH_REQUIRES_ABO = 'cross_match_requires_abo'
  # Settings that can be changed, with what they mean
  SETTINGS = {
    CROSS_MATCH_REQUIRES_ABO => 'Cross-match results can only be entered after the ABO And RhD Blood Grouping ' \
                                'results of the same order'
  }.freeze

  def self.enabled?(lab_location_id, name)
    return false if lab_location_id.blank?

    find_by(lab_location_id:, name:)&.value == 'true'
  end

  def as_json(options = {})
    super(options.merge(only: %i[id lab_location_id name value]))
  end
end
