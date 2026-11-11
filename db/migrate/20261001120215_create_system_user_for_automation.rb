class CreateSystemUserForAutomation < ActiveRecord::Migration[7.0]
  SYSTEM_USERNAME ='system'

  def up
    callback_skipped = false
    return if User.find_by(username: SYSTEM_USERNAME)

    person = Person.create!( first_name: 'System', 
                             last_name: 'Automation',
                             sex: 'Other')

    User.skip_callback(:create, :after, :set_default_preferences)
    callback_skipped = true

    User.create!(
      person: person, 
      username: SYSTEM_USERNAME,
      password: SecureRandom.urlsafe_base64(32),
      is_active: 0 
    )
  ensure
    User.set_callback(:create, :after, :set_default_preferences) if callback_skipped
  end
  
  def down 
    system_user = User.find_by(username: SYSTEM_USERNAME)
    return unless system_user

    person = system_user.person
    system_user.destroy
    person.destroy
  end 
end
