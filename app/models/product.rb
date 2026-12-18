class Product < ApplicationRecord
  has_many :stock_items
  has_many :warehouses, through: :stock_items
end
