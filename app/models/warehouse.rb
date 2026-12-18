class Warehouse < ApplicationRecord
  has_many :stock_items, dependent: :restrict_with_error
  has_many :products, through: :stock_items
  has_many :users, dependent: :restrict_with_error
  has_one_attached :document

  validates :name, presence: true
  validate :validate_document_file

  private

  def validate_document_file
    return unless document.attached?

    if document.blob.byte_size > 15.megabytes
      errors.add(:document, "должен быть не больше 15 МБ")
    end
  end
end
