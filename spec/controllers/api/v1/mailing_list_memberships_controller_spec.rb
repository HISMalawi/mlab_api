# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Api::V1::MailingListMembershipsController, type: :controller do
  let(:mailing_list) { instance_double(MailingList, id: 12) }
  let(:controller_instance) { described_class.new }

  before do
    controller_instance.instance_variable_set(:@mailing_list, mailing_list)
  end

  describe '#add_membership' do
    it 'creates a user membership scoped to the mailing list and returns it' do
      user = instance_double(User, id: 34)
      membership = double('membership')
      relation = double('unscoped memberships')
      lookup = { mailing_list_id: mailing_list.id, user_id: user.id }

      allow(MailingListUserMembership).to receive(:unscoped).and_return(relation)
      allow(relation).to receive(:find_by).with(lookup).and_return(nil)
      expect(MailingListUserMembership).to receive(:create!)
        .with(mailing_list: mailing_list, user: user).and_return(membership)

      result = controller_instance.send(:add_membership, MailingListUserMembership, :user, user)

      expect(result).to eq(membership)
    end

    it 'restores an existing role membership without creating a duplicate' do
      role = instance_double(Role, id: 56)
      membership = double('membership')
      relation = double('unscoped memberships')
      lookup = { mailing_list_id: mailing_list.id, role_id: role.id }
      restore_attributes = { voided: 0, voided_by: nil, voided_reason: nil, voided_date: nil }

      allow(MailingListRoleMembership).to receive(:unscoped).and_return(relation)
      allow(relation).to receive(:find_by).with(lookup).and_return(membership)
      expect(membership).to receive(:update!).with(restore_attributes)

      result = controller_instance.send(:add_membership, MailingListRoleMembership, :role, role)

      expect(result).to eq(membership)
    end
  end

  describe '#remove_membership' do
    it 'finds the membership within the selected mailing list before voiding it' do
      relation = double('unscoped memberships')
      membership = double('membership', voided: 0)
      lookup = { mailing_list_id: mailing_list.id, user_id: 34 }
      current_user = instance_double(User, id: 78)

      allow(MailingListUserMembership).to receive(:unscoped).and_return(relation)
      allow(relation).to receive(:find_by!).with(lookup).and_return(membership)
      allow(User).to receive(:current).and_return(current_user)
      expect(membership).to receive(:destroy).with(by: current_user.id)

      controller_instance.send(:remove_membership, MailingListUserMembership, :user_id, 34)
    end

    it 'does not void an already voided membership again' do
      relation = double('unscoped memberships')
      membership = double('membership', voided: 1)

      allow(MailingListRoleMembership).to receive(:unscoped).and_return(relation)
      allow(relation).to receive(:find_by!).and_return(membership)
      expect(membership).not_to receive(:destroy)

      controller_instance.send(:remove_membership, MailingListRoleMembership, :role_id, 56)
    end
  end
end