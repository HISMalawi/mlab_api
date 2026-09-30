# frozen_string_literal: true

# PrintLayout model for managing different print format templates
class PrintLayout < VoidableRecord
  validates :name, uniqueness: true, presence: true
  validates :layout_type, presence: true, inclusion: { in: %w[a4 thermal_80mm thermal_110mm] }
  
  LAYOUT_TYPES = %w[a4 thermal_80mm thermal_110mm].freeze
  
  def self.default_for_layout_type(layout_type)
    find_by(layout_type: layout_type, is_default: true)
  end
  
  def self.for_test_type(test_type_name)
    where(target_test_type: test_type_name)
  end
end