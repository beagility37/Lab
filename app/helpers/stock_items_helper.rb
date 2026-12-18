module StockItemsHelper
  LOW_STOCK_THRESHOLD = 5

  def low_stock?(quantity)
    quantity.present? && quantity < LOW_STOCK_THRESHOLD
  end

  def stock_sort_heading(label, key)
    active = @sort == key
    next_direction = active && @direction == "asc" ? "desc" : "asc"
    attributes = { scope: "col", class: ("text-end" if key == "quantity") }
    attributes[:aria] = { sort: @direction == "asc" ? "ascending" : "descending" } if active

    content_tag(:th, attributes) do
      link_to label, stock_items_path(
        sort: key,
        direction: next_direction,
        query: @query.presence,
        warehouse_id: @warehouse_id
      )
    end
  end
end
