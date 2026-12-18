class Warehouse < ApplicationRecord
  has_many :stock_items, inverse_of: :warehouse, dependent: :restrict_with_error
  has_many :products, through: :stock_items
  has_many :users, dependent: :restrict_with_error
  has_one_attached :document
  accepts_nested_attributes_for :stock_items, allow_destroy: true, reject_if: :all_blank

  validates :name, presence: true
  validate :validate_document_file
  validate :unique_stock_products

  private

  def unique_stock_products
    counts = stock_items.reject(&:marked_for_destruction?).filter_map(&:product_id).tally
    if counts.values.any? { |count| count > 1 }
      errors.add(:stock_items, "должны содержать одну строку на товар")
    end
  end

  def validate_document_file
    return unless document.attached?

    if document.blob.byte_size > 15.megabytes
      errors.add(:document, "должен быть не больше 15 МБ")
    end
  end
end
