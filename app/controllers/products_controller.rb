class ProductsController < InventoryController
  before_action :require_admin, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_product, only: [:show, :edit, :update, :destroy]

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
    @product = Product.new(product_params.merge(quantity: 0))
    if @product.save
      redirect_to @product, notice: "Товар добавлен.", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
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

  def set_product
    @product = product_scope.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :sku, :price)
  end
end
