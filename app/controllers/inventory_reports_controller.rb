class InventoryReportsController < InventoryController
  before_action :no_store

  def stock
    @stock_items = stock_item_scope.includes(:product, :warehouse).order(:id)
    render xlsx: "stock", filename: "warehouse-stock.xlsx"
  end

  def totals
    @totals = stock_item_scope.group(:product_id).sum(:quantity)
    @products = product_scope.order(:name, :id)
    render xlsx: "totals", filename: "product-stock-totals.xlsx"
  end
end
