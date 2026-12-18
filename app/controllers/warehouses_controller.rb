class WarehousesController < InventoryController
  before_action :set_warehouse, only: [:show, :edit, :update, :destroy]

  def index
    @warehouses = Warehouse.order(:name, :id)
  end

  def show
    @stock_items = @warehouse.stock_items.includes(:product, :warehouse).order(:id)
  end

  def new
    @warehouse = Warehouse.new
  end

  def create
    @warehouse = Warehouse.new(warehouse_params)
    if @warehouse.save
      redirect_to @warehouse, notice: "Склад добавлен.", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @warehouse.update(warehouse_params)
      redirect_to @warehouse, notice: "Изменения сохранены.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @warehouse.destroy
      redirect_to warehouses_path, notice: "Склад удалён.", status: :see_other
    else
      redirect_to @warehouse, alert: "Нельзя удалить склад с остатками.", status: :see_other
    end
  end

  private

  def set_warehouse
    @warehouse = Warehouse.find(params[:id])
  end

  def warehouse_params
    params.require(:warehouse).permit(:name, :location)
  end
end
