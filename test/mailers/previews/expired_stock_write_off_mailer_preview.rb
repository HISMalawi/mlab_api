class ExpiredStockWriteOffMailerPreview < ActionMailer::Preview
  def notification
    ExpiredStockWriteOffMailer.notification(
      StockTransaction.order(created_date: :desc).limit(2)
    )
  end
end