# frozen_string_literal: true

module MachineService
  # Deletes analyser results that "Fetch results" will not need any more, so machine_results stays small.
  # Run nightly by MachineResultCleanupJob. A row is deleted when, by the time the machine last wrote it:
  #   finished    - every test on its order that uses the measure is finished (verified, voided, not done or
  #                 rejected), and the row is more than 7 days old
  #   not_ordered - no test on its order uses the measure (analysers send whole panels), or it matches no order
  #                 (QC/control samples, mistyped ids), and the row is more than 30 days old
  #   stale       - any row more than 90 days old, even for a test that was never finished
  # Results for open tests younger than 90 days are kept, so a verifier can still fetch them.
  class CleanupService
    FINISHED_STATUSES = %w[verified issued voided not-done test-rejected specimen-rejected].freeze
    FINISHED_AFTER = 7.days
    NOT_ORDERED_AFTER = 30.days
    STALE_AFTER = 90.days
    BATCH_SIZE = 10_000

    # Walks the table in primary-key ranges and deletes in small batches, so analysers posting results are never
    # blocked for long. Returns the number of rows deleted (or, with dry_run, that would be deleted) per rule.
    # start_id skips rows with a lower id (to resume an interrupted run, or check a slice of the table).
    def self.call(dry_run: false, now: Time.current, batch_size: BATCH_SIZE, start_id: nil)
      new(dry_run:, now:, batch_size:, start_id:).call
    end

    def initialize(dry_run:, now:, batch_size:, start_id:)
      @dry_run = dry_run
      @now = now
      @batch_size = batch_size
      @start_id = start_id
    end

    def call
      counts = { 'finished' => 0, 'not_ordered' => 0, 'stale' => 0 }
      first_id = (@start_id ? MachineResult.where('id >= ?', @start_id) : MachineResult).minimum(:id)
      last_id = MachineResult.maximum(:id)
      return log(counts) unless first_id

      finished_status_ids = Status.where(name: FINISHED_STATUSES).pluck(:id)
      (first_id..last_id).step(@batch_size) do |from|
        rows = MachineResult.connection.select_rows(batch_sql(from, from + @batch_size, finished_status_ids))
        next if rows.empty?

        rows.each { |(_id, rule)| counts[rule] += 1 }
        MachineResult.where(id: rows.map(&:first)).delete_all unless @dry_run
      end
      log(counts)
    end

    private

    # Rows in [from, to) to delete, with the rule that applies. The rules are checked in the order listed above.
    def batch_sql(from, to, finished_status_ids)
      MachineResult.sanitize_sql_array([<<~SQL.squish, {
        SELECT id, rule FROM (
          SELECT mr.id,
                 CASE
                   WHEN COUNT(t.id) > 0
                        AND SUM(t.status_id NOT IN (:finished) AND COALESCE(t.voided, 0) = 0) = 0 THEN 'finished'
                   WHEN COUNT(t.id) = 0 AND mr.updated_at < :not_ordered_before THEN 'not_ordered'
                   WHEN mr.updated_at < :stale_before THEN 'stale'
                 END AS rule
          FROM machine_results mr
          LEFT JOIN orders o ON o.accession_number = mr.tracking_number
          LEFT JOIN (tests t
                     JOIN test_type_indicator_mappings m
                       ON m.test_types_id = t.test_type_id AND COALESCE(m.voided, 0) = 0)
                 ON t.order_id = o.id AND m.test_indicators_id = mr.indicator_id
          WHERE mr.id >= :from AND mr.id < :to AND mr.updated_at < :finished_before
          GROUP BY mr.id, mr.updated_at
        ) candidates
        WHERE rule IS NOT NULL
      SQL
        from:, to:,
        finished: finished_status_ids.presence || [0],
        finished_before: @now - FINISHED_AFTER,
        not_ordered_before: @now - NOT_ORDERED_AFTER,
        stale_before: @now - STALE_AFTER
      }])
    end

    def log(counts)
      Rails.logger.info(
        "[MachineResultCleanup] #{@dry_run ? 'would delete' : 'deleted'} #{counts.values.sum} machine results " \
        "(#{counts.map { |rule, n| "#{rule}: #{n}" }.join(', ')})"
      )
      counts
    end
  end
end
