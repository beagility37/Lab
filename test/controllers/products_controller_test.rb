require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @warehouse = Warehouse.create!(name: "Основной склад")
    @other_warehouse = Warehouse.create!(name: "Резервный склад")
    @product = Product.create!(name: "Коробка", sku: "BOX-TEST", price: 80, quantity: 0)
    @other_product = Product.create!(name: "Поддон", sku: "PAL-TEST", price: 150, quantity: 0)
    StockItem.create!(warehouse: @warehouse, product: @product, quantity: 5)
    StockItem.create!(warehouse: @other_warehouse, product: @product, quantity: 8)
    StockItem.create!(warehouse: @other_warehouse, product: @other_product, quantity: 10)
  end

  test "index redirects visitors to sign in" do
    get products_url

    assert_redirected_to new_user_session_url
  end

  test "index lists all products and total balances for administrators" do
    sign_in User.create!(email: "admin@example.test", password: SecureRandom.hex(12), role: :admin)

    get products_url

    assert_response :success
    assert_select "tbody tr", count: 2
    assert_select "tbody tr", text: /BOX-TEST.*13/
    assert_select "tbody tr", text: /PAL-TEST.*10/
  end

  test "index lists products and balances for the stockkeeper's warehouse" do
    sign_in User.create!(email: "stockkeeper@example.test", password: SecureRandom.hex(12),
                        role: :stockkeeper, warehouse: @warehouse)

    get products_url

    assert_response :success
    assert_select "tbody tr", count: 1
    assert_select "tbody tr", text: /BOX-TEST.*5/
    assert_select "tbody tr", text: /PAL-TEST/, count: 0
  end
end
