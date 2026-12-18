class Product < ApplicationRecord
  IMAGE_CONTENT_TYPES = %w[image/jpeg image/png image/webp image/gif].freeze
  IMAGE_LIMIT = 5.megabytes

  has_many :stock_items, dependent: :restrict_with_error
  has_many :warehouses, through: :stock_items
  has_many_attached :images
  has_one_attached :cover

  validates :sku, presence: true, uniqueness: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :validate_image_files

  private

  def validate_image_files
    { images: images.blobs, cover: Array(cover.blob) }.each do |attribute, blobs|
      blobs.each do |blob|
        errors.add(attribute, "должны быть в формате JPEG, PNG, WebP или GIF") unless IMAGE_CONTENT_TYPES.include?(blob.content_type)
        errors.add(attribute, "должны быть не больше 5 МБ") if blob.byte_size > IMAGE_LIMIT
      end
    end
  end
end
