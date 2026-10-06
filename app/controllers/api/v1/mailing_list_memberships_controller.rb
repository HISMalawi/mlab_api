# frozen_string_literal: true

module Api
  module V1
    class MailingListMembershipsController < ApplicationController
      before_action :set_mailing_list

      def index
        render json: {
          users: user_memberships,
          roles: role_memberships
        }
      end

      def add_user
        membership = restore_or_create(
          MailingListUserMembership,
          user_id: User.find(params[:user_id]).id
        )

        render json: membership, status: :created
      end

      def remove_user
        membership = @mailing_list.mailing_list_user_memberships.find_by!(user_id: params[:user_id])
        membership.destroy(by: User.current.id)

        render json: { message: MessageService::RECORD_DELETED }
      end

      def add_role
        membership = restore_or_create(
          MailingListRoleMembership,
          role_id: Role.find(params[:role_id]).id
        )

        render json: membership, status: :created
      end

      def remove_role
        membership = @mailing_list.mailing_list_role_memberships.find_by!(role_id: params[:role_id])
        membership.destroy(by: User.current.id)

        render json: { message: MessageService::RECORD_DELETED }
      end

      private

      def set_mailing_list
        @mailing_list = MailingList.find(params[:id])
      end

      def restore_or_create(model, attributes)
        membership = model.unscoped.find_or_initialize_by(
          attributes.merge(mailing_list_id: @mailing_list.id)
        )

        membership.update!(
          voided: 0,
          voided_by: nil,
          voided_reason: nil,
          voided_date: nil
        )

        membership
      end

      def user_memberships
        @mailing_list.mailing_list_user_memberships.includes(user: :person).map do |membership|
          {
            membership_id: membership.id,
            user_id: membership.user.id,
            username: membership.user.username,
            name: membership.user.full_name,
            email: membership.user.email
          }
        end
      end

      def role_memberships
        @mailing_list.mailing_list_role_memberships.includes(:role).map do |membership|
          {
            membership_id: membership.id,
            role_id: membership.role.id,
            name: membership.role.name
          }
        end
      end
    end
  end
end