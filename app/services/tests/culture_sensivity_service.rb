module Tests
  module CultureSensivityService
    class << self
      def get_culture_obs(culture_ob)
        test_ =  Test.find(culture_ob.test_id).test_type.name
        {
          culture_obs_id: culture_ob.id,
          user: UserManagement::UserService.find_user(culture_ob.creator),
          test_type: test_,
          description: culture_ob.description,
          observation_date: culture_ob.observation_datetime
        }
      end

      def culture_ob_all(culture_obs)
        c_obj = []
        culture_obs.each do |culture_ob|
          c_obj << get_culture_obs(culture_ob)
        end
        c_obj
      end

      def drug_susceptibility_test_results(params)
        test_id = params.require(:test_id)
        organism_id = params.require(:organism_id)
        drugs = params[:drugs]

        # Growth recorded without AST: no drugs are supplied, but the organism
        # still needs to be persisted so the report can show "Growth of
        # <organism>". Keep a placeholder row (drug_id is nil; belongs_to :drug
        # is optional) that get_drug_susceptibility_test_results surfaces as an
        # organism with no drugs.
        if drugs.blank?
          result = [DrugSusceptibility.find_or_create_by(test_id:, organism_id:, drug_id: nil)]
          queue_nlims_sync(test_id)
          return result
        end

        # A real AST result supersedes any earlier growth-only placeholder.
        DrugSusceptibility.where(test_id:, organism_id:, drug_id: nil).find_each(&:destroy)

        result = drugs.collect do |drug|
          d = DrugSusceptibility.find_or_create_by(test_id:, organism_id:, drug_id: drug[:drug_id])
          d.update!(zone: drug[:zone], interpretation: drug[:interpretation], mic: drug[:mic])
          d
        end
        queue_nlims_sync(test_id)
        result
      end

      # Organisms and AST travel with the test's NLIMS payload, so re-send the
      # test whenever they change.
      def queue_nlims_sync(test_id)
        test = Test.find_by(id: test_id)
        return unless test&.status

        UnsyncOrder.create(test_or_order_id: test.id, data_not_synced: test.status, data_level: 'test', sync_status: 0)
      end

      def get_drug_susceptibility_test_results(test_id)
        results = DrugSusceptibility.where(test_id:)
        return [] if results.blank?

        results = results.as_json
        data = results.collect do |organism|
          {
            test_id: organism["test_id"],
            organism_id: organism["organism_id"],
            name: Organism.find(organism["organism_id"]).name,
              drugs: results.select { |r| r["organism_id"] == organism["organism_id"] && r["drug_id"].present? }.map do |drug|
                drug["name"] = Drug.where(id: drug["drug_id"]).first&.name
                drug
              end
          }
        end
        data.uniq { |r| r[:organism_id] }
      end

      def culture_observation(test_id)
        culture_obs = CultureObservation.where(test_id:)
        return [] if culture_obs.blank?

        culture_ob_all(culture_obs)
      end

      def delete_drug_susceptibility_test_results(params)
        drug_suscep_test_results = DrugSusceptibility.where(
          test_id: params.require(:test_id),
          organism_id: params.require(:organism_id)
        )
        drug_suscep_test_results.each do |drug_suscep_test_result|
          drug_suscep_test_result.void('Deleted the test susceptibility results')
        end
        queue_nlims_sync(params.require(:test_id))
      end

      def serialiaze_drug_suscep_test_results(results, culture_obs)
        results_ = []
        results.each do |result|
          results_ << {
            test_id: result.test_id,
            organism_id: result.organism_id,
            organism_name: result.organism.name,
            drug_id: result.drug_id,
            drug_name: result.drug.name,
            zone: result.zone,
            interpretation: result.interpretation,
            mic: result.mic
          }
        end
        {
          culture_observations: culture_ob_all(culture_obs),
          drug_suscep_test_results: results_
        }
      end
    end
  end
end
