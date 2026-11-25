# frozen_string_literal: true

module MachineService
  # Reads the results analysers posted for an order ("Fetch results" on the result page)
  class ReadingService
    attr_accessor :accession_number

    def initialize(accession_number:)
      @accession_number = accession_number
    end

    def read
      MachineResult.where(tracking_number: @accession_number)
    end
  end
end
