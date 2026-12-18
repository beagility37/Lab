require "test_helper"

class StockItemReplacementTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @product = Product.create!(name: "Коробка", sku: "BOX-REPLACE", price: 80, quantity: 0)
    @warehouse = Warehouse.create!(name: "Склад")
    @stock_item = StockItem.create!(product: @product, warehouse: @warehouse, quantity: 5)
    sign_in User.create!(email: "admin@example.test", password: SecureRandom.hex(12), role: :admin)
  end

  test "the product form replaces a removed row for the same warehouse" do
    patch product_url(@product), params: {
      product: { stock_items_attributes: replacement_rows(warehouse_id: @warehouse.id) }
    }

    assert_response :see_other
    assert_redirected_to product_url(@product)
    assert_replacement_saved
  end

  test "the warehouse form replaces a removed row for the same product" do
    patch warehouse_url(@warehouse), params: {
      warehouse: { stock_items_attributes: replacement_rows(product_id: @product.id) }
    }

    assert_response :see_other
    assert_redirected_to warehouse_url(@warehouse)
    assert_replacement_saved
  end

  test "the product form keeps the original row when the replacement is invalid" do
    patch product_url(@product), params: {
      product: { stock_items_attributes: replacement_rows(warehouse_id: @warehouse.id, quantity: -1) }
    }

    assert_response :unprocessable_content
    assert_equal 1, @product.stock_items.count
    assert_equal 5, @stock_item.reload.quantity
    assert_equal 5, @product.reload.quantity
  end

  test "the product form rejects another row when the existing row is kept" do
    patch product_url(@product), params: {
      product: { stock_items_attributes: { "0" => { warehouse_id: @warehouse.id, quantity: 17 } } }
    }

    assert_response :unprocessable_content
    assert_equal 1, @product.stock_items.count
    assert_equal 5, @stock_item.reload.quantity
  end

  private

  def replacement_rows(quantity: 17, **attributes)
    {
      "0" => { id: @stock_item.id, _destroy: "1" },
      "1" => attributes.merge(quantity: quantity)
    }
  end

  def assert_replacement_saved
    assert_not StockItem.exists?(@stock_item.id)
    @product.reload
    assert_equal [17], @product.stock_items.pluck(:quantity)
    assert_equal 17, @product.quantity
  end
end
