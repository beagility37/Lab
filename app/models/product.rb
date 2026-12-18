class Product < ApplicationRecord
  has_many :stock_items
  has_many :warehouses, through: :stock_items

  validates :sku, presence: true, uniqueness: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
