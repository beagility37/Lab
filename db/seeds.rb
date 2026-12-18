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

  accounts = [
    [ENV["WAREHOUSE_ADMIN_EMAIL"], ENV["WAREHOUSE_ADMIN_PASSWORD"], "admin", nil],
    [ENV["WAREHOUSE_STOCKKEEPER_EMAIL"], ENV["WAREHOUSE_STOCKKEEPER_PASSWORD"], "stockkeeper", central]
  ]

  accounts.each do |email, password, role, warehouse|
    next if email.blank? && password.blank?
    raise ArgumentError, "Для роли #{role} нужны и адрес электронной почты, и пароль." if email.blank? || password.blank?

    user = User.find_or_initialize_by(email: email.strip.downcase)
    if user.new_record?
      user.update!(password: password, role: role, warehouse: warehouse)
    elsif user.role != role || user.warehouse_id != warehouse&.id
      raise ArgumentError, "Существующая учётная запись не соответствует роли #{role} или складу."
    end
  end
end
