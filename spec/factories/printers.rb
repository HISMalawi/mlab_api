# frozen_string_literal: true

FactoryBot.define do
  factory :printer do
    sequence(:name) { |n| "Printer #{n}" }
    description { 'Test printer' }
    printer_type { 'laser' }
    paper_width { 210 }
    is_adhesive { false }
    ip_address { nil }
    port { nil }
    location { 'Main Laboratory' }

    trait :thermal_80mm do
      printer_type { 'thermal_80mm' }
      paper_width { 80 }
      is_adhesive { true }
      ip_address { '192.168.1.100' }
      port { 9100 }
      location { 'Blood Bank' }
    end

    trait :thermal_110mm do
      printer_type { 'thermal_110mm' }
      paper_width { 110 }
      is_adhesive { false }
      ip_address { '192.168.1.101' }
      port { 9100 }
      location { 'Main Laboratory' }
    end
  end
end