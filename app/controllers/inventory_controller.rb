class InventoryController < ApplicationController
  before_action :authenticate_user!

  rescue_from ActiveRecord::RecordNotUnique do
    render plain: "Такая запись уже существует.", status: :conflict
  end

  private

  def require_admin
    return if current_user.admin?

    render plain: "Это действие доступно администратору.", status: :forbidden
  end

  def warehouse_scope
    return Warehouse.all if current_user.admin?

    Warehouse.where(id: current_user.warehouse_id)
  end

  def stock_item_scope
    return StockItem.all if current_user.admin?

    StockItem.where(warehouse_id: current_user.warehouse_id)
  end

  def product_scope
    return Product.all if current_user.admin?

    Product.where(id: stock_item_scope.select(:product_id))
  end
end
