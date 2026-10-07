# frozen_string_literal: true

FactoryBot.define do
  factory :facility do
    sequence(:name) { |n| "Facility #{n}" }
    code { "FAC#{n}" }
  end

  factory :facility_section do
    sequence(:name) { |n| "Section #{n}" }
    facility
  end

  factory :person do
    sequence(:first_name) { |n| "John#{n}" }
    last_name { 'Doe' }
    middle_name { nil }
    sex { 'M' }
    date_of_birth { 20.years.ago }

    trait :female do
      sex { 'F' }
    end
  end

  factory :client do
    person
    uuid { SecureRandom.uuid }
  end

  factory :encounter do
    client
    facility_section
    encounter_type { create(:encounter_type) }
    sample_collected_time { Time.now }
  end

  factory :encounter_type do
    sequence(:name) { |n| "Encounter Type #{n}" }
  end

  factory :order do
    accession_number { "ACC#{SecureRandom.hex(4).upcase}" }
    tracking_number { "TRK#{SecureRandom.hex(4).upcase}" }
    encounter
    requested_by { 'Test Doctor' }
    priority { create(:priority) }
    creator { create(:user).id }
  end

  factory :priority do
    sequence(:name) { |n| "Priority #{n}" }
  end

  factory :test_type do
    sequence(:name) { |n| "Test Type #{n}" }
    preferred_name { "Preferred #{n}" }
    nlims_code { "NLIMS_TT_#{n}" }
    department { create(:department) }
    specimen { create(:specimen) }
  end

  factory :department do
    sequence(:name) { |n| "Department #{n}" }
  end

  factory :specimen do
    sequence(:name) { |n| "Specimen #{n}" }
    preferred_name { "Preferred Specimen #{n}" }
  end

  factory :test do
    order
    test_type
    specimen
    status { 'pending' }
  end

  factory :test_indicator do
    sequence(:name) { |n| "Indicator #{n}" }
    preferred_name { "Preferred #{n}" }
    test_type
  end

  factory :test_result do
    test
    test_indicator
    value { '10.5' }
  end

  factory :status do
    sequence(:name) { |n| "Status #{n}" }
  end

  factory :test_status do
    test
    status
    creator { create(:user).id }
  end

  factory :user do
    sequence(:username) { |n| "user#{n}" }
    sequence(:email) { |n| "user#{n}@example.com" }
    password { 'password123' }
    person
    role { create(:role) }
  end

  factory :role do
    sequence(:name) { |n| "Role #{n}" }
  end

  factory :post_crossmatch_process do
    test
    facility_section
    collected_by { 'Nurse' }
    collection_date { Time.now }
    transfusion_outcome { 'Compatible' }
    returned { false }
  end

  factory :order_status do
    sequence(:name) { |n| "Order Status #{n}" }
  end
end