# frozen_string_literal: true

# "Fetch results" looks machine results up by accession number (tracking_number) alone, which the old unique index
# (indicator_id, tracking_number) cannot serve, so every click scanned the whole table. The same unique index with the
# columns swapped serves that lookup, the "results available" check and the analysers' insert/update alike.
#
# Both changes run in one ALTER so the table is never without its uniqueness rule, and online (ALGORITHM=INPLACE,
# LOCK=NONE) so analysers can keep posting results while the index is built; MySQL refuses rather than locking.
class ReorderMachineResultsUniqueIndex < ActiveRecord::Migration[7.0]
  OLD_INDEX = 'index_machine_results_on_indicator_id_and_tracking_number'
  NEW_INDEX = 'index_machine_results_on_tracking_number_and_indicator_id'

  def up
    return if index_name_exists?(:machine_results, NEW_INDEX)

    execute <<~SQL.squish
      ALTER TABLE machine_results
        ADD UNIQUE INDEX #{NEW_INDEX} (tracking_number, indicator_id),
        #{"DROP INDEX #{OLD_INDEX}," if index_name_exists?(:machine_results, OLD_INDEX)}
        ALGORITHM=INPLACE, LOCK=NONE
    SQL
  end

  def down
    return if index_name_exists?(:machine_results, OLD_INDEX)

    execute <<~SQL.squish
      ALTER TABLE machine_results
        ADD UNIQUE INDEX #{OLD_INDEX} (indicator_id, tracking_number),
        #{"DROP INDEX #{NEW_INDEX}," if index_name_exists?(:machine_results, NEW_INDEX)}
        ALGORITHM=INPLACE, LOCK=NONE
    SQL
  end
end
