# frozen_string_literal: true

FactoryBot.define do
  factory :test_type_test_indicator do
    test_type
    test_indicator
    unit { 'mg/dL' }
  end
end