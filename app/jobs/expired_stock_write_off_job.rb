class ExpiredStockWriteOffJob
  include Sidekiq::Job 

  SYSTEM_USERNAME = 'system'

  def perform 
    User.current = User.find_by!(username: SYSTEM_USERNAME)

    StockManagement::ExpiredStockWriteOffService.call
  ensure
    User.current = nil 
  end

end