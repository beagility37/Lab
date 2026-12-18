class InventoryController < ApplicationController
  rescue_from ActiveRecord::RecordNotUnique do
    render plain: "Такая запись уже существует.", status: :conflict
  end
end
