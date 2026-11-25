# frozen_string_literal: true

# Nightly removal of analyser results that "Fetch results" no longer needs (see MachineService::CleanupService).
class MachineResultCleanupJob
  include Sidekiq::Job

  def perform
    MachineService::CleanupService.call
  end
end
