module ApplicationHelper
  def format_stock_quantity(quantity)
    return "—" if quantity.nil?

    "#{number_with_delimiter(quantity, delimiter: ' ')} шт."
  end
end
