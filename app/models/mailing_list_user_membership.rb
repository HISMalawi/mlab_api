class MailingListUserMembership < VoidableRecord
  belongs_to :mailing_list
  belongs_to :user
end