class InventoryReportsController < InventoryController
  before_action :no_store

  def stock
    @stock_items = detailed_stock_items
    render xlsx: "stock", filename: "warehouse-stock.xlsx"
  end

  def totals
    @totals = stock_item_scope.group(:product_id).sum(:quantity)
    @products = product_scope.order(:name, :id)
    render xlsx: "totals", filename: "product-stock-totals.xlsx"
  end

  def product_card
    @product = product_scope.find(params[:id])
    @stock_items = stock_item_scope.where(product_id: @product.id).includes(:warehouse).order(:id)
    download_docx("product-#{@product.id}.docx")
  end

  def statement
    @stock_items = detailed_stock_items
    download_docx("warehouse-stocktaking.docx")
  end

  private

  def detailed_stock_items
    stock_item_scope.includes(:product, :warehouse).order(:id)
  end

  def download_docx(filename)
    contents = render_to_string(action_name, formats: [:docx], layout: false)
    send_data contents, filename: filename, type: Mime[:docx], disposition: :attachment
  end
end
