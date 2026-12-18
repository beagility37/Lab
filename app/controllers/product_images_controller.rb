class ProductImagesController < ApplicationController
  def show
    blob = ActiveStorage::Blob.find_signed(params[:signed_id])
    unless blob && Product::IMAGE_CONTENT_TYPES.include?(blob.content_type) &&
        blob.attachments.exists?(record_type: "Product", name: ["images", "cover"])
      raise ActiveRecord::RecordNotFound
    end

    send_data blob.download, filename: blob.filename.to_s, type: blob.content_type, disposition: "inline"
  end
end
