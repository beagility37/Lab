class User < ApplicationRecord
  devise :database_authenticatable, :validatable

  enum :role, { admin: "admin", stockkeeper: "stockkeeper" }, validate: true

  belongs_to :warehouse, optional: true
  validates :warehouse, presence: true, if: :stockkeeper?
end
