class RecalculateProductQuantities < ActiveRecord::Migration[7.1]
  def up
    execute <<~SQL
      UPDATE products
         SET quantity = COALESCE((
           SELECT SUM(stock_items.quantity)
             FROM stock_items
            WHERE stock_items.product_id = products.id
         ), 0)
    SQL
  end

  def down
  end
end
