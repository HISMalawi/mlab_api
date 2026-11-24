# frozen_string_literal: true

module MachineService
  # Stores a result posted by an analyser, one row per order and measure, until "Fetch results" picks it up
  class WriteService
    attr_accessor :order, :machine_name, :measure_id, :result

    def initialize(accession_number:, machine_name:, measure_id:, result:)
      @order = Order.find_by(accession_number: "#{GlobalService.current_location.code}#{accession_number}")
      @order ||= Order.find_by(accession_number:)
      @order ||= Order.find_by(tracking_number: accession_number)
      @machine_name = machine_name
      measure_unscoped = TestIndicator.unscoped.find_by(id: measure_id) || TestIndicator.unscoped.find_by(nlims_code: measure_id)
      measure = TestIndicator.find_by(nlims_code: measure_unscoped&.nlims_code) if measure_unscoped&.nlims_code.present?
      measure ||= TestIndicator.find_by(name: measure_unscoped&.name)
      @measure_id = measure&.id || measure_unscoped&.id || measure_id
      @measure = measure
      @result = result
    end

    def write
      return unless order.present?
      return unless @measure_id.present?

      value = rearrange_sign(@result)
      return if value.blank?

      MachineResult.find_or_create_by!(indicator_id: @measure_id, tracking_number: @order.accession_number)
                   .update(value: value, machine_name: @machine_name, indicator_name: @measure&.name)
    end

    private

    # Drops a trailing -/+ sign (and any '*') that some analysers append to the value
    def rearrange_sign(value)
      return value if value.nil?

      value = value.strip
      match = value.match?(/\s?[+-]$/)
      value = value.gsub('*', '')
      return value.strip unless match

      number = value[0..-2].strip
      number.to_s
    end
  end
end
