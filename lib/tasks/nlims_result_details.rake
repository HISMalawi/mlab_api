# frozen_string_literal: true

namespace :nlims do
  # Tests synced before IBLIS sent reference ranges, rejection reasons, remarks
  # and culture/AST to NLIMS. Re-queues them so NlimsSyncNowJob sends the full
  # test payload (Nlims::Sync.test_payload) again.
  #
  #   FROM=2026-11-01 bundle exec rake nlims:resend_result_details
  desc 'Re-send tests updated since FROM to NLIMS with their result details'
  task resend_result_details: :environment do
    from = Date.parse(ENV.fetch('FROM', 30.days.ago.to_date.to_s))
    tests = Test.where('updated_date >= ?', from).select(&:status)
    tests.each do |test|
      UnsyncOrder.create!(test_or_order_id: test.id, data_not_synced: test.status, data_level: 'test', sync_status: 0)
    end
    puts "Queued #{tests.size} tests for NLIMS since #{from}"
  end
end
