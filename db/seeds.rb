ApplicationRecord.transaction do
  central = Warehouse.find_or_create_by!(name: "Центральный склад") do |warehouse|
    warehouse.location = "г. Москва, Складская ул., д. 10"
  end

  reserve = Warehouse.find_or_create_by!(name: "Резервный склад") do |warehouse|
    warehouse.location = "г. Москва, Логистический проезд, д. 5"
  end

  merchandise = [
    { sku: "BOX-001", name: "Картонная коробка", price: "85.00", balances: { central => 120, reserve => 70 } },
    { sku: "TAPE-002", name: "Упаковочная лента", price: "145.50", balances: { central => 160, reserve => 90 } },
    { sku: "PAL-003", name: "Деревянный поддон", price: "950.00", balances: { central => 35 } },
    { sku: "FILM-004", name: "Стрейч-плёнка", price: "410.00", balances: { reserve => 55 } },
    { sku: "LABEL-005", name: "Рулон этикеток", price: "240.00", balances: { central => 45, reserve => 30 } }
  ]

  merchandise.each do |entry|
    balances = entry.fetch(:balances)
    product = Product.find_or_create_by!(sku: entry.fetch(:sku)) do |item|
      item.name = entry.fetch(:name)
      item.price = entry.fetch(:price)
      item.quantity = balances.values.sum
    end

    balances.each do |warehouse, quantity|
      StockItem.find_or_create_by!(product: product, warehouse: warehouse) do |stock_item|
        stock_item.quantity = quantity
      end
    end
  end
end
