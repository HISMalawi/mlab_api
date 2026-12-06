class MailingList < VoidableRecord
  has_many :mailing_list_user_memberships, dependent: :destroy
  has_many :users, through: :mailing_list_user_memberships

  has_many :mailing_list_role_memberships, dependent: :destroy
  has_many :roles, through: :mailing_list_role_memberships

  validates :name, :notification_key, presence: true, uniqueness: true

  def recipient_emails
    direct_user_ids = mailing_list_user_memberships.where(voided: [nil, 0]).select(:user_id)

    role_user_ids = UserRoleMapping
      .joins(:role)
      .where(role_id: mailing_list_role_memberships.where(voided: [nil, 0]).select(:role_id))
      .where(retired: [nil, 0])
      .select(:user_id)

    User
      .where(id: direct_user_ids)
      .or(User.where(id: role_user_ids))
      .where(is_active: false, voided: [nil, 0])
      .where.not(email: [nil, ""])
      .distinct
      .pluck(:email)
  end
end