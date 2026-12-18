require "test_helper"

class StockItemTest < ActiveSupport::TestCase
  setup do
    @product = Product.create!(name: "Коробка", sku: "BOX-TEST", price: 80, quantity: 0)
    @warehouse = Warehouse.create!(name: "Основной склад")
    @other_warehouse = Warehouse.create!(name: "Резервный склад")
  end

  test "quantity must be a nonnegative integer" do
    item = StockItem.new(product: @product, warehouse: @warehouse)

    [-1, 2.5].each do |quantity|
      item.quantity = quantity
      assert_not item.valid?
      assert item.errors[:quantity].present?
    end

    item.quantity = 0
    assert item.valid?
  end

  test "a product can appear only once in each warehouse" do
    StockItem.create!(product: @product, warehouse: @warehouse, quantity: 5)
    duplicate = StockItem.new(product: @product, warehouse: @warehouse, quantity: 10)

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:product_id, :taken)
    duplicate.warehouse = @other_warehouse
    assert duplicate.valid?
  end

  test "standalone validation still sees a duplicate marked for removal by its product" do
    existing = @product.stock_items.create!(warehouse: @warehouse, quantity: 5)
    @product.stock_items_attributes = [
      { id: existing.id, _destroy: "1" },
      { warehouse_id: @warehouse.id, quantity: 17 }
    ]
    replacement = @product.stock_items.find(&:new_record?)

    assert_not replacement.valid?
    assert replacement.errors.of_kind?(:product_id, :taken)
  end

  test "product total follows creation, update and deletion of a stock item" do
    StockItem.create!(product: @product, warehouse: @other_warehouse, quantity: 3)
    item = @warehouse.stock_items.build(product: @product, quantity: 5)

    assert_difference -> { @product.reload.quantity }, 5 do
      item.save!
    end

    assert_difference -> { @product.reload.quantity }, 7 do
      item.update!(quantity: 12)
    end

    assert_difference -> { @product.reload.quantity }, -12 do
      item.destroy!
    end
    assert_equal 3, @product.reload.quantity
  end
end
