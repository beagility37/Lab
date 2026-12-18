class StockItemsController < InventoryController
  before_action :set_stock_item, only: [:show, :edit, :update, :destroy]
  before_action :load_form_options, only: [:new, :create, :edit, :update]

  def index
    @stock_items = StockItem.includes(:product, :warehouse).order(:id)
  end

  def show
  end

  def new
    @stock_item = StockItem.new
  end

  def create
    @stock_item = StockItem.new(stock_item_params)
    if @stock_item.save
      redirect_to @stock_item, notice: "Остаток добавлен.", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @stock_item.update(stock_item_params)
      redirect_to @stock_item, notice: "Изменения сохранены.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @stock_item.destroy!
    redirect_to stock_items_path, notice: "Остаток удалён.", status: :see_other
  end

  private

  def set_stock_item
    @stock_item = StockItem.find(params[:id])
  end

  def load_form_options
    @products = Product.order(:name, :id)
    @warehouses = Warehouse.order(:name, :id)
  end

  def stock_item_params
    params.require(:stock_item).permit(:product_id, :warehouse_id, :quantity)
  end
end
