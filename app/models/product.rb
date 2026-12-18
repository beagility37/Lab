class Product < ApplicationRecord
  IMAGE_CONTENT_TYPES = %w[image/jpeg image/png image/webp image/gif].freeze
  IMAGE_LIMIT = 5.megabytes

  has_many :stock_items, inverse_of: :product, dependent: :restrict_with_error
  has_many :warehouses, through: :stock_items
  has_many_attached :images
  has_one_attached :cover
  accepts_nested_attributes_for :stock_items, allow_destroy: true, reject_if: :all_blank

  validates :sku, presence: true, uniqueness: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :validate_image_files
  validate :unique_stock_warehouses

  private

  def unique_stock_warehouses
    counts = stock_items.reject(&:marked_for_destruction?).filter_map(&:warehouse_id).tally
    if counts.values.any? { |count| count > 1 }
      errors.add(:stock_items, "должны содержать одну строку на склад")
    end
  end

  def validate_image_files
    { images: images.blobs, cover: Array(cover.blob) }.each do |attribute, blobs|
      blobs.each do |blob|
        errors.add(attribute, "должны быть в формате JPEG, PNG, WebP или GIF") unless IMAGE_CONTENT_TYPES.include?(blob.content_type)
        errors.add(attribute, "должны быть не больше 5 МБ") if blob.byte_size > IMAGE_LIMIT
      end
    end
  end
end
