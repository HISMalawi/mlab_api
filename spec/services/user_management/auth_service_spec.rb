# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UserManagement::AuthService do
  describe '.update_sign_in_info' do
    it 'issues a token that authenticates when legacy users have no email' do
      user = create_user_without_email('auth-user', 'existing-version')
      create_user_without_email('other-user', 'other-version')

      allow(UserManagement::UserService).to receive(:find_user).with(user.id).and_return({ id: user.id })

      described_class.update_sign_in_info(user)
      token = described_class.jwt_token_payload(user)[:token]

      authenticated_user = described_class.authenticate("Bearer #{token}")
      expect(authenticated_user&.id).to eq(user.id)
      expect(user.reload.token_version).not_to eq('existing-version')
    end
  end

  def create_user_without_email(username, token_version)
    person = Person.create!(first_name: username, last_name: 'Test', sex: 'Other')
    user = User.new(
      person:,
      username:,
      email: nil,
      token_version:,
      is_active: 0,
      voided: 0
    )
    user.save!(validate: false)
    user
  end
end
