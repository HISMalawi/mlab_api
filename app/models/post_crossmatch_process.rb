# frozen_string_literal: true

# Model for post cross match process
class PostCrossmatchProcess < VoidableRecord
  belongs_to :test
  belongs_to :facility_section
  before_create :set_collection_date
  before_create :set_returned_detail
  before_create :set_expiry_date

  def set_collection_date
    self.collection_date ||= Time.now
  end

  def set_returned_detail
    return unless returned

    self.returned_date ||= Time.now
  end

  def set_expiry_date
    self.expiry_date ||= (collection_date + 35.days) if collection_date
  end
end
