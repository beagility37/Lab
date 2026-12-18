class StockItemsController < InventoryController
  SORT_COLUMNS = {
    "name" => Product.arel_table[:name],
    "sku" => Product.arel_table[:sku],
    "warehouse" => Warehouse.arel_table[:name],
    "quantity" => StockItem.arel_table[:quantity]
  }.freeze

  before_action :set_stock_item, only: [:show, :edit, :update, :destroy]
  before_action :load_form_options, only: [:new, :create, :edit, :update]

  def index
    filters = params.permit(:query, :warehouse_id, :sort, :direction)
    @query = filters[:query].to_s.strip
    @warehouse_id = filters[:warehouse_id].presence
    @sort = filters[:sort].presence_in(SORT_COLUMNS.keys)
    @direction = filters[:direction] == "desc" ? "desc" : "asc"
    @warehouses = warehouse_scope.order(:name, :id)
    @stock_items = stock_item_scope.includes(:product, :warehouse).order(:id)
    @stock_items = @stock_items.where(warehouse_id: @warehouse_id) if @warehouse_id
    if @query.present?
      term = "%#{ActiveRecord::Base.sanitize_sql_like(@query)}%"
      @stock_items = @stock_items.joins(:product).where(
        "products.name ILIKE :term OR products.sku ILIKE :term", term: term
      )
    end

    if @sort
      column = SORT_COLUMNS.fetch(@sort)
      ordering = @direction == "desc" ? column.desc : column.asc
      @stock_items = @stock_items.joins(:product, :warehouse).reorder(ordering, StockItem.arel_table[:id].asc)
    end

    # Turbo keeps the stream Accept header when following a form redirect.
    if request.format.turbo_stream? && (turbo_frame_request? || params[:format] == "turbo_stream")
      render turbo_stream: turbo_stream.update("stock_results", partial: "stock_items/results")
    else
      render :index, formats: [:html]
    end
  end

  def show
  end

  def new
    @stock_item = stock_item_scope.new
  end

  def create
    @stock_item = stock_item_scope.new(stock_item_params)
    if @stock_item.save
      redirect_to @stock_item, notice: "Остаток добавлен.", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @stock_item.update(stock_item_params)
      redirect_to @stock_item, notice: "Изменения сохранены.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @stock_item.destroy!
    redirect_to stock_items_path, notice: "Остаток удалён.", status: :see_other
  end

  private

  def set_stock_item
    @stock_item = stock_item_scope.find(params[:id])
  end

  def load_form_options
    @products = Product.order(:name, :id)
    @warehouses = warehouse_scope.order(:name, :id)
  end

  def stock_item_params
    attributes = params.require(:stock_item).permit(:product_id, :warehouse_id, :quantity)
    return attributes if current_user.admin?

    selected_warehouse = attributes[:warehouse_id].presence
    if selected_warehouse && selected_warehouse.to_s != current_user.warehouse_id.to_s
      raise ActiveRecord::RecordNotFound
    end

    attributes.merge(warehouse_id: current_user.warehouse_id)
  end
end
