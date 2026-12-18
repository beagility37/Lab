module StockItemsHelper
  LOW_STOCK_THRESHOLD = 5

  def low_stock?(quantity)
    quantity.present? && quantity < LOW_STOCK_THRESHOLD
  end
end
