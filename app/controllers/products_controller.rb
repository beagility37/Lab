class ProductsController < InventoryController
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  def index
    @products = Product.order(:name, :id)
  end

  def show
    @stock_items = @product.stock_items.includes(:product, :warehouse).order(:id)
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params.merge(quantity: 0))
    if @product.save
      redirect_to @product, notice: "Товар добавлен.", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Изменения сохранены.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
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
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :sku, :price)
  end
end
