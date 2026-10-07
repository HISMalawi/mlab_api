# frozen_string_literal: true

FactoryBot.define do
  factory :print_layout do
    sequence(:name) { |n| "Print Layout #{n}" }
    layout_type { 'a4' }
    template_config { { header: 'TEST REPORT', fields: ['patient_name'], barcode: true }.to_json }
    target_test_type { nil }
    is_default { false }

    trait :thermal_80mm do
      layout_type { 'thermal_80mm' }
    end

    trait :thermal_110mm do
      layout_type { 'thermal_110mm' }
    end

    trait :default do
      is_default { true }
    end

    trait :for_crossmatch do
      target_test_type { 'Cross-match' }
    end

    trait :for_blood_transfusion do
      target_test_type { 'Blood Transfusion' }
    end
  end
end