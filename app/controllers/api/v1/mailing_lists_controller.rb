# frozen_string_literal: true

module Api
  module V1
    class MailingListsController < ApplicationController
      def index
        mailing_lists = MailingList.order(:name)

        render json: mailing_lists.map { |mailing_list|
          {
            id: mailing_list.id,
            name: mailing_list.name,
            notification_key: mailing_list.notification_key
          }
        }
      end
    end
  end
end