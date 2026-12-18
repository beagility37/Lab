class Warehouse < ApplicationRecord
  has_many :stock_items, dependent: :restrict_with_error
  has_many :products, through: :stock_items
  has_many :users, dependent: :restrict_with_error

  validates :name, presence: true
end
