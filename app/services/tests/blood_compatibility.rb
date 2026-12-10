# frozen_string_literal: true

module Tests
  # Blood group compatibility between a patient and a blood pack, from config/blood_compatibility.yml.
  # Only used to warn on result entry; nothing is ever blocked by it. The file is re-read when it changes.
  module BloodCompatibility
    CONFIG_PATH = Rails.root.join('config', 'blood_compatibility.yml')
    GROUPS = %w[A+ A- B+ B- AB+ AB- O+ O-].freeze
    # "A RhD Positive", "AB RhD Negative ", "O+", "B Pos" ...
    GROUP_PATTERN = /\A\s*(AB|A|B|O)\s*(?:Rh\s*D?\s*)?(positive|negative|pos|neg|\+|-)\s*\z/i

    class << self
      # "A RhD Positive" => "A+"; nil when the value is not a blood group
      def group_code(value)
        match = GROUP_PATTERN.match(value.to_s)
        return nil if match.nil?

        "#{match[1].upcase}#{match[2].downcase.start_with?('p') || match[2] == '+' ? '+' : '-'}"
      end

      # What the cross-match result page needs to warn about packs that do not suit this patient:
      # { patient_group: "A+", products: { "whole blood" => ["A+", "A-"], "platelets" => nil, ... },
      #   default: [...] } where nil means the product is not checked. nil when the patient group is unknown.
      def for_patient(patient_value)
        patient = group_code(patient_value)
        return nil if patient.nil?

        rules = config.fetch('products', {})
        products = {}
        rules.each_value do |rule|
          Array(rule['names']).each { |name| products[name.to_s.strip.downcase] = allowed(rule, patient) }
        end
        { patient_group: patient, products:, default: allowed(rules[config['default']], patient) }
      end

      # true / false, or nil when it cannot be told (unknown group or product not checked)
      def compatible?(patient_value, pack_value, product_type = nil)
        compatibility = for_patient(patient_value)
        pack = group_code(pack_value)
        return nil if compatibility.nil? || pack.nil?

        name = product_type.to_s.strip.downcase
        packs = compatibility[:products].key?(name) ? compatibility[:products][name] : compatibility[:default]
        packs.nil? ? nil : packs.include?(pack)
      end

      def config
        mtime = File.mtime(CONFIG_PATH)
        return @config if @config && @config_mtime == mtime

        @config_mtime = mtime
        @config = YAML.safe_load(File.read(CONFIG_PATH)) || {}
      end

      private

      def allowed(rule, patient)
        return nil if rule.nil? || rule['check'] == false

        Array(rule.dig('compatible', patient)).map(&:to_s)
      end
    end
  end
end
