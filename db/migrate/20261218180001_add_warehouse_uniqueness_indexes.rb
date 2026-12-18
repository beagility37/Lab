class AddWarehouseUniquenessIndexes < ActiveRecord::Migration[7.1]
  def change
    add_index :products, :sku, unique: true
    add_index :stock_items, [:product_id, :warehouse_id], unique: true
  end
end
