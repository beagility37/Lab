class ProductsController < InventoryController
  before_action :require_admin, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_product, only: [:show, :edit, :update, :destroy]
  before_action :load_stock_choices, only: [:new, :create, :edit, :update]

  def index
    @products = product_scope.order(:name, :id)
    @quantities = stock_item_scope.group(:product_id).sum(:quantity) if current_user.stockkeeper?
  end

  def show
    @stock_items = stock_item_scope.where(product_id: @product.id).includes(:product, :warehouse).order(:id)
    @quantity = current_user.admin? ? @product.quantity : @stock_items.sum(:quantity)
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(quantity: 0)
    assign_product_attributes
    if @product.save
      redirect_to @product, notice: "Товар добавлен.", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    assign_product_attributes
    if @product.save
      redirect_to @product, notice: "Изменения сохранены.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path, notice: "Товар удалён.", status: :see_other
    else
      redirect_to @product, alert: "Нельзя удалить товар, пока он числится на складе.", status: :see_other
    end
  end

  private

  def load_stock_choices
    @warehouses = warehouse_scope.order(:name, :id)
  end

  def set_product
    @product = product_scope.find(params[:id])
  end

  def product_params
    params.require(:product).permit(
      :name, :sku, :price, :cover, images: [],
      stock_items_attributes: [:id, :warehouse_id, :quantity, :_destroy]
    )
  end

  def assign_product_attributes
    attributes = product_params
    uploads = Array(attributes.delete(:images)).reject(&:blank?)
    cover = attributes.delete(:cover).presence
    unless uploads.all?(ActionDispatch::Http::UploadedFile) && (cover.nil? || cover.is_a?(ActionDispatch::Http::UploadedFile))
      raise ActionController::BadRequest, "Expected uploaded image files"
    end

    @product.assign_attributes(attributes)
    @product.images = @product.images.blobs + uploads if uploads.any?
    @product.cover = cover if cover
  end
end
