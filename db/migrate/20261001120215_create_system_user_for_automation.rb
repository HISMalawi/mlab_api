class CreateSystemUserForAutomation < ActiveRecord::Migration[7.0]
  SYSTEM_USERNAME ='system'

  def up
    callback_skipped = false
    return if User.unscoped.exists?(username: SYSTEM_USERNAME)

    person = Person.create!( first_name: 'System',
                             last_name: 'Automation',
                             sex: 'Other',
                             voided: 0)

    User.skip_callback(:create, :after, :set_default_preferences)
    callback_skipped = true

    # Skip model validations: the current User model validates `email`, but
    # the users.email column is only added by a later migration
    # (CreateMailingLists), so validating here raises NoMethodError.
    # Username uniqueness is already guarded by the early return above.
    User.new(
      person: person,
      username: SYSTEM_USERNAME,
      password: SecureRandom.urlsafe_base64(32),
      is_active: 0,
      voided: 0
    ).save!(validate: false)
  ensure
    User.set_callback(:create, :after, :set_default_preferences) if callback_skipped
  end
  
  def down 
    system_user = User.unscoped.find_by(username: SYSTEM_USERNAME)
    return unless system_user

    person = system_user.person
    system_user.destroy
    person.destroy
  end 
end
