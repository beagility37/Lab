class WarehousesController < InventoryController
  before_action :require_admin, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_warehouse, only: [:show, :edit, :update, :destroy]
  before_action :load_stock_choices, only: [:new, :create, :edit, :update]

  def index
    @warehouses = warehouse_scope.order(:name, :id)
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
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @warehouse.update(warehouse_params)
      redirect_to @warehouse, notice: "Изменения сохранены.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @warehouse.destroy
      redirect_to warehouses_path, notice: "Склад удалён.", status: :see_other
    else
      redirect_to @warehouse, alert: "Нельзя удалить склад с остатками или назначенными кладовщиками.", status: :see_other
    end
  end

  private

  def load_stock_choices
    @products = product_scope.order(:name, :id)
  end

  def set_warehouse
    @warehouse = warehouse_scope.find(params[:id])
  end

  def warehouse_params
    attributes = params.require(:warehouse).permit(
      :name, :location, :document,
      stock_items_attributes: [:id, :product_id, :quantity, :_destroy]
    )
    document = attributes[:document].presence
    if document && !document.is_a?(ActionDispatch::Http::UploadedFile)
      raise ActionController::BadRequest, "Expected an uploaded document"
    end
    attributes.delete(:document) unless document
    attributes
  end
end
