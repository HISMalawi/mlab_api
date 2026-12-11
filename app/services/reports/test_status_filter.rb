# frozen_string_literal: true

module Reports
  # The test statuses a report counts as done: completed and verified, plus issued, which a verified
  # cross-match becomes once its blood is collected from the lab. Ids are looked up by name because
  # issued was added later, so its id differs between sites.
  module TestStatusFilter
    DONE = %w[completed verified issued].freeze
    # completed and verified, as seeded, for a database without the statuses
    SEEDED_DONE_IDS = [4, 5].freeze

    class << self
      # SQL list for raw report queries, e.g. "(4, 5, 12)"
      def done_ids
        ids = Status.where(name: DONE).order(:id).pluck(:id).presence || SEEDED_DONE_IDS
        "(#{ids.join(', ')})"
      end
    end
  end
end
