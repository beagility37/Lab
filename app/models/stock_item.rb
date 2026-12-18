class StockItem < ApplicationRecord
  belongs_to :product, inverse_of: :stock_items
  belongs_to :warehouse, inverse_of: :stock_items, touch: true

  before_validation :assign_default_quantity, on: :create
  after_save :recalculate_product_quantities
  after_destroy :recalculate_product_quantities

  validates :quantity, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :product_id, uniqueness: {
    scope: :warehouse_id,
    conditions: ->(item) { where.not(id: item.stock_item_ids_pending_removal) },
    message: :already_stocked
  }

  def stock_item_ids_pending_removal
    [:product, :warehouse].flat_map do |association_name|
      owner = association(association_name).target
      # Autosave deletes these rows before writing replacements. A standalone save cannot delete them.
      next [] unless owner&.validation_context

      owner.association(:stock_items).target.filter_map do |item|
        item.id if item.marked_for_destruction?
      end
    end
  end

  private

  def assign_default_quantity
    self.quantity = 0 if quantity_before_type_cast.in?([nil, ""])
  end

  def recalculate_product_quantities
    product_ids = [product_id]
    product_ids << product_id_before_last_save unless destroyed?

    # Serialize totals while allowing concurrent foreign-key checks on the same product.
    Product.where(id: product_ids.compact).order(:id).lock("FOR NO KEY UPDATE").each do |product|
      product.update_columns(quantity: product.stock_items.sum(:quantity), updated_at: Time.current)
    end
  end
end
