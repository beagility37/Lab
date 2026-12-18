class Warehouse < ApplicationRecord
  has_many :stock_items
  has_many :products, through: :stock_items

  validates :name, presence: true
end
