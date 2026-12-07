# frozen_string_literal: true

module Api
  module V1
    # Settings that differ per lab location
    class LabLocationPreferencesController < ApplicationController
      # Every lab location with the value of every setting (settings that were never set are off)
      def index
        saved = LabLocationPreference.all.group_by(&:lab_location_id)
        render json: {
          settings: LabLocationPreference::SETTINGS.map { |name, description| { name:, description: } },
          lab_locations: LabLocation.order(:name).map do |location|
            values = (saved[location.id] || []).to_h { |preference| [preference.name, preference.value == 'true'] }
            { id: location.id, name: location.name,
              values: LabLocationPreference::SETTINGS.keys.to_h { |name| [name, values.fetch(name, false)] } }
          end
        }
      end

      # Switches a setting on or off for one lab location
      def update
        name = params.require(:name)
        unless LabLocationPreference::SETTINGS.key?(name)
          render json: { error: "Unknown lab location setting: #{name}" }, status: :unprocessable_entity and return
        end

        lab_location = LabLocation.find(params.require(:lab_location_id))
        preference = LabLocationPreference.unscoped.find_or_initialize_by(lab_location_id: lab_location.id, name:)
        preference.update!(value: ActiveModel::Type::Boolean.new.cast(params[:value]) ? 'true' : 'false', voided: 0)
        render json: preference
      end
    end
  end
end
