class WarehouseDocumentsController < InventoryController
  before_action :require_admin

  def show
    warehouse = warehouse_scope.find(params[:warehouse_id])
    raise ActiveRecord::RecordNotFound unless warehouse.document.attached?

    document = warehouse.document
    send_data document.download, filename: document.filename.to_s, type: "application/octet-stream", disposition: "attachment"
    response.headers["Cache-Control"] = "private, no-store"
  end
end
