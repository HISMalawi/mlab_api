class Printer < VoidableRecord
  validates :name, uniqueness: true, presence: true
  validates :printer_type, presence: true, inclusion: { in: %w[laser thermal_80mm thermal_110mm] }
  validates :port, numericality: { only_integer: true }, allow_nil: true
  validates :paper_width, numericality: { only_integer: true }, allow_nil: true

  enum printer_type: {
    laser: 'laser',
    thermal_80mm: 'thermal_80mm', 
    thermal_110mm: 'thermal_110mm'
  }

  def thermal?
    printer_type.in?(%w[thermal_80mm thermal_110mm])
  end

  def self.thermal_printers
    where(printer_type: %w[thermal_80mm thermal_110mm])
  end

  def self.laser_printers
    where(printer_type: 'laser')
  end

  def self.by_location(location)
    where(location: location)
  end
end