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
        user = User.find(params[:user_id])
        membership = add_membership(MailingListUserMembership, :user, user)

        render json: membership, status: :created
      end

      def remove_user
        remove_membership(MailingListUserMembership, :user_id, params[:user_id])

        render json: { message: MessageService::RECORD_DELETED }
      end

      def add_role
        role = Role.find(params[:role_id])
        membership = add_membership(MailingListRoleMembership, :role, role)

        render json: membership, status: :created
      end

      def remove_role
        remove_membership(MailingListRoleMembership, :role_id, params[:role_id])

        render json: { message: MessageService::RECORD_DELETED }
      end

      private

      def set_mailing_list
        @mailing_list = MailingList.find(params[:id])
      end

      def add_membership(membership_class, member_type, member)
        member_key = "#{member_type}_id".to_sym
        lookup = { mailing_list_id: @mailing_list.id, member_key => member.id }
        membership = membership_class.unscoped.find_by(lookup)

        if membership
          membership.update!(voided: 0, voided_by: nil, voided_reason: nil, voided_date: nil)
        else
          membership = membership_class.create!(mailing_list: @mailing_list, member_type => member)
        end

        membership
      rescue ActiveRecord::RecordNotUnique
        membership = membership_class.unscoped.find_by!(lookup)
        membership.update!(voided: 0, voided_by: nil, voided_reason: nil, voided_date: nil)
        membership
      end

      def remove_membership(membership_class, member_key, member_id)
        membership = membership_class.unscoped.find_by!(
          mailing_list_id: @mailing_list.id,
          member_key => member_id
        )
        membership.destroy(by: User.current.id) unless membership.voided == 1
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