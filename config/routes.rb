# frozen_string_literal: true

require 'sidekiq/web'
require 'sidekiq/cron/web'

# Basic auth for the /sidekiq dashboard, credentials read from config/application.yml:
#   sidekiq:
#     username: admin
#     password: change_me
# Fails closed: if the credentials are missing, every login attempt is rejected.
sidekiq_web_config = begin
  YAML.load_file(Rails.root.join('config/application.yml'), aliases: true)&.fetch('sidekiq', nil) || {}
rescue Errno::ENOENT
  {}
end

Sidekiq::Web.use Rack::Auth::Basic, 'Sidekiq' do |username, password|
  expected_username = sidekiq_web_config['username'].to_s
  expected_password = sidekiq_web_config['password'].to_s

  if expected_username.empty? || expected_password.empty?
    Rails.logger.error('Sidekiq dashboard locked: config/application.yml is missing sidekiq.username/sidekiq.password')
    next false
  end

  # Evaluate both comparisons so timing does not reveal which one failed
  username_ok = ActiveSupport::SecurityUtils.secure_compare(username.to_s, expected_username)
  password_ok = ActiveSupport::SecurityUtils.secure_compare(password.to_s, expected_password)
  username_ok & password_ok
end

Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/'
  mount Rswag::Api::Engine => '/'
  mount Sidekiq::Web => '/sidekiq'
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  namespace :api, defaults: { format: :html } do
    namespace :v1 do
      resources :print_reports, only: %i[index] do
        collection do
          get '/stock_order/:id' => 'print_reports#stock_order', as: :stock_order
        end
      end
    end
  end

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :interfacer, only: %i[index] do
        collection do
          get '/fetch_results/' => 'interfacer#fetch_results'
          get '/result_available/' => 'interfacer#result_available'
          get '/genexpert/' => 'interfacer#process_external_machine_results'
        end
      end
      resources :specimen do
        collection do
          get '/test_types/' => 'specimen#specimen_test_type'
        end
      end
      resources :roles do
        collection do
          put '/update_permissions/' => 'roles#update_permissions'
        end
      end
      resources :mailing_lists, only: %i[index] do
        member do
          get :members, to: 'mailing_list_memberships#index'
          post 'users/:user_id', to: 'mailing_list_memberships#add_user'
          delete 'users/:user_id', to: 'mailing_list_memberships#remove_user'
          post 'roles/:role_id', to: 'mailing_list_memberships#add_role'
          delete 'roles/:role_id', to: 'mailing_list_memberships#remove_role'
        end
      end
      resources :mail_logs, only: [] do
        member do
          post :delivery_status
          post :retry_delivery
        end
      end
      resources :encounter_types
      resources :encounter_type_facility_section_mappings do
        collection do
          get '/facility_sections/' => 'encounter_type_facility_section_mappings#encounter_type_facility_sections'
        end
      end
      resources :specimen_test_type_mappings
      resources :instruments
      resources :departments
      resources :privileges
      resources :drugs
      resources :lab_locations
      get '/lab_location_preferences' => 'lab_location_preferences#index'
      put '/lab_location_preferences' => 'lab_location_preferences#update'
      resources :organisms do
        collection do
          get '/get_organisms_based_test_type' => 'organisms#get_organisms_based_test_type'
        end
      end
      resources :test_panels
      resources :test_results do
        collection do
          get '/blood_packs' => 'test_results#blood_packs'
          get '/entry_suggestions' => 'test_results#entry_suggestions'
          post '/blood_packs/authorize' => 'test_results#authorize_blood_packs'
        end
      end
      resources :facilities
      resources :facility_sections
      resources :statuses
      resources :status_reasons
      resources :tests do
        collection do
          get '/:client_id/report' => 'tests#report'
          get '/find_oerr_test' => 'tests#oerr_find_test'
        end
      end

      get '/analytics/home' => 'analytics#home_dashboard'

      get '/printout/accession_number' => 'printout#print_accession_number'
      get '/printout/tracking_number' => 'printout#print_tracking_number'
      post '/printout/patient_zebra_report' => 'printout#print_zebra_report'
      post '/printout/patient_report' => 'printout#print_patient_report'
      post '/printout/general_report' => 'printout#print_general_report'
      post '/printout/stock_order/:id' => 'printout#print_stock_order'
      resources :test_types do
        collection do
          get '/test_indicator_types/' => 'test_types#test_indicator_types'
          get '/by_department' => 'test_types#department_test_types'
          post '/:id/can_be_ordered' => 'test_types#can_be_ordered'
        end
      end
      resources :users do
        collection do
          put '/activate/:id' => 'users#activate'
          put 'change_password/:id' => 'users#update_password'
          put 'change_username/:id' => 'users#change_username'
        end
      end
      post '/auth/login' => 'auth#login'
      post '/auth/application_login' => 'auth#application_login'
      get '/auth/refresh_token/' => 'auth#refresh_token'
      get '/auth/logout' => 'auth#logout'
      resources :clients do
        collection do
          get '/identifier_types/' => 'clients#identifier_types'
          get '/search_dde' => 'clients#dde_search_client'
          get '/search_by_name' => 'clients#search_by_name'
          get '/search_physical_address' => 'clients#search_physical_address'
        end
      end
      resources :orders do
        collection do
          get '/search_by_accession_or_tracking_number' => 'orders#search_by_accession_or_tracking_number'
          post '/add_test_to_order' => 'orders#add_test_to_order'
          post '/merge_order_from_nlims' => 'orders#merge_order_from_nlims'
          get '/search_order_from_nlims_by_tracking_number' => 'orders#search_order_from_nlims_by_tracking_number'
          get '/search_by_requesting_clinician' => 'orders#search_by_requesting_clinician'
          get '/search_by_collected_by' => 'orders#search_by_collected_by'
          post '/add_order_to_encounter' => 'orders#add_order_to_encounter'
        end
      end

      resources :diseases
      resources :test_statuses, only: %i[index] do
        collection do
          get '/all' => 'test_statuses#get_test_statuses'
          put '/:test_id/not_received' => 'test_statuses#not_received'
          put '/:test_id/started' => 'test_statuses#started'
          put '/:test_id/completed' => 'test_statuses#completed'
          put '/:test_id/verified' => 'test_statuses#verified'
          put '/:test_id/voided' => 'test_statuses#voided'
          put '/:test_id/not_done' => 'test_statuses#not_done'
          put '/:test_id/rejected' => 'test_statuses#rejected'
        end
      end
      resources :global do
        collection do
          get 'current_api_tag' => 'global#current_git_tag'
          get 'nlims_status' => 'global#nlims_status'
          get 'app_settings' => 'global#app_settings'
          put 'app_settings/:app_setting_id' => 'global#update_app_settings'
          get 'preferences' => 'global#preferences'
        end
      end
      resources :priorities
      resources :surveillances
      resources :order_statuses, only: %i[index] do
        collection do
          put '/rejected' => 'order_statuses#specimen_rejected'
          put '/accepted' => 'order_statuses#specimen_accepted'
          put '/not-collected' => 'order_statuses#specimen_not_collected'
        end
      end
      resources :culture_observations do
        collection do
          post '/drug_susceptibility_test_results' => 'culture_observations#drug_susceptibility_test_results'
          put '/drug_susceptibility_test_results/delete' => 'culture_observations#delete_drug_susceptibility_test_results'
          get '/get_drug_susceptibility_test_results' => 'culture_observations#get_drug_susceptibility_test_results'
        end
      end
      resources :printers do
        collection do
          get '/last_used' => 'printers#last_used'
        end
      end
      resources :moh_reports do
        collection do
          get '/report_indicators' => 'moh_reports#report_indicators'
          get '/haematology' => 'moh_reports#haematology'
          get '/blood_bank' => 'moh_reports#blood_bank'
          get '/biochemistry' => 'moh_reports#biochemistry'
          get '/parasitology' => 'moh_reports#parasitology'
          get '/microbiology' => 'moh_reports#microbiology'
          get '/serology' => 'moh_reports#serology'
          get '/tb-report' => 'moh_reports#tb_report'
        end
      end
      resources :reports do
        collection do
          get '/daily_reports/daily_log' => 'daily_reports#daily_log'
          get '/daily_reports/blood_donor_register' => 'daily_reports#blood_donor_register'
        end
      end
      resources :reports do
        collection do
          get '/aggregate/lab_statistics' => 'aggregate_report#lab_statistics'
          get '/aggregate/drilldown' => 'aggregate_report#drilldown'
          get '/aggregate/malaria_report' => 'aggregate_report#malaria_report'
          get '/aggregate/user_statistics' => 'aggregate_report#user_statistics'
          get '/aggregate/infection' => 'aggregate_report#infection'
          get '/aggregate/turn_around_time' => 'aggregate_report#turn_around_time'
          get '/aggregate/rejected' => 'aggregate_report#rejected'
          get '/aggregate/culture/general_counts' => 'aggregate_report#general_count'
          get '/aggregate/culture/wards_based_counts' => 'aggregate_report#wards_based_count'
          get '/aggregate/culture/organisms_based_counts' => 'aggregate_report#organisms_based_count'
          get '/aggregate/culture/organisms_wards_counts' => 'aggregate_report#organisms_in_wards_count'
          get '/aggregate/culture/ast' => 'aggregate_report#ast'
          get '/aggregate/department' => 'aggregate_report#department_report'
          get '/aggregate/tb_tests' => 'aggregate_report#tb_tests'
          get '/aggregate/printed_results' => 'aggregate_report#printed_results'
        end
      end
      resources :stock_units
      resources :stock_categories
      resources :stock_suppliers
      resources :stock_locations
      resources :stock_items do
        collection do
          post '/import' => 'stock_items#import'
        end
      end
      resources :stocks
      resources :stock_transaction_types
      resources :stock_orders do
        collection do
          get '/check_voucher_number' => 'stock_orders#check_voucher_number_if_already_used'
          get '/stock_statuses' => 'stock_orders#stock_statuses'
        end
      end
      resources :stock_order_statuses do
        collection do
          put '/approve_order_request' => 'stock_order_statuses#approve_stock_order_request'
          put '/reject_order' => 'stock_order_statuses#reject_stock_order'
          put '/approve_stock_requisition_request' => 'stock_order_statuses#approve_stock_requisition_request'
          put '/reject_requisition' => 'stock_order_statuses#reject_stock_requisition'
          post '/receive_requisition' => 'stock_order_statuses#receive_stock_requisition'
          put '/receive_stock_order' => 'stock_order_statuses#receive_stock_order'
          put '/stock_requisition_not_collected' => 'stock_order_statuses#stock_requisition_not_collected'
          put '/approve_stock_order_receipt' => 'stock_order_statuses#approve_stock_order_receipt'
          put '/approve_stock_requisition' => 'stock_order_statuses#approve_stock_requisition'
        end
      end
      resources :stock_pharmacy_approver_and_issuers
      resources :stock_movements do
        collection do
          get '/deduction_allowed' => 'stock_movement#stock_deduction_allowed'
          post '/issue_stock_out' => 'stock_movement#issue_stock_out'
          put '/approve_issue_out' => 'stock_movement#approve_stock_movement'
          get '/stock_items_with_respective_transaction' => 'stock_movement#stock_items_with_respective_transaction'
          get '/transactions' => 'stock_movement#stock_transaction_list'
          get '/stock_movement_with_respective_transaction' => 'stock_movement#stock_movement_with_respective_transaction'
          put '/reject_issue_out' => 'stock_movement#reject_stock_movement'
          put '/adjust_stock' => 'stock_movement#stock_adjustment'
          put '/reverse_stock_adjustment' => 'stock_movement#reverse_stock_adjustment'
          post '/receive_external_stock' => 'stock_movement#receive_stock_from_supplier_or_facility'
        end
      end
      resources :stock_adjustment_reasons
      resources :stock_reports do
        collection do
          get '/stock_movement' => 'stock_reports#stock_movement_report'
          get '/lot_reconciliation' => 'stock_reports#lot_reconciliation_report'
        end
      end
      get '/check_for_new_test_catalog_version' => 'sync_test_catalog#check_new_test_catalog_version'
      post '/sync_test_catalog' => 'sync_test_catalog#sync_test_catalog'
      get '/test_catalog_versions' => 'sync_test_catalog#test_catalog_versions'
      resources :whonet do
        collection do
          get 'report' => 'whonet#whonet_report'
          get 'report/csv' => 'whonet#whonet_report_csv'
        end
      end
      resources :post_crossmatch_processes do
        collection do
          get 'pack_number_exist' => 'post_crossmatch_processes#pack_number_exist'
        end
      end
      resources :user_preferences
      resources :encounters

      # Test attributes routes
      resources :attributes, only: %i[index show create update destroy]

      resources :test_types do
        resources :attributes, controller: 'test_type_attributes', only: %i[index create] do
          collection do
            get '/for_order' => 'test_type_attributes#for_order'
          end
        end
      end

      resources :test_type_attributes, only: %i[show update destroy]

      resources :tests do
        resources :attribute_values, controller: 'test_attribute_values', only: %i[index create] do
          collection do
            post '/bulk_save' => 'test_attribute_values#bulk_save'
          end
        end
      end

      resources :test_attribute_values, only: %i[show update destroy]
    end
  end
end
