# frozen_string_literal: true

# Post crossmatch process service
# This service handles the post crossmatch process for blood transfusions
module PostCrossmatchProcessService
  # This module contains methods for managing the post crossmatch process
  class << self
    # This method creates a new post crossmatch process record
    def create_or_update_post_crossmatch_process(params)
      ActiveRecord::Base.transaction do
        existing_process = PostCrossmatchProcess.find_by(test_id: params[:test_id])
        process = if existing_process
                    existing_process.update!(params)
                    existing_process
                  else
                    PostCrossmatchProcess.create!(params)
                  end
        issue_blood(process)
        process
      end
    end

    # Collecting the blood of a verified cross-match issues it: the test moves to "issued", recorded against the
    # logged in user (the issuer). Outcome and return updates of an already issued test change nothing.
    def issue_blood(process)
      return if process.collected_by.blank?

      test = process.test
      return unless test&.status.to_s.casecmp?('verified')

      issued = Status.find_by!(name: 'issued')
      TestCatalog::TestStatusesService.update_test_status(TestStatus.new(test_id: test.id), issued)
    end

    def pack_number_exist?(pack_number)
      PostCrossmatchProcess.find_by(pack_number:).present?
    end
  end
end
