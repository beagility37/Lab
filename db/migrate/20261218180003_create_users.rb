class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |table|
      table.string :email, null: false
      table.string :encrypted_password, null: false
      table.string :role, default: "stockkeeper", null: false
      table.references :warehouse, foreign_key: true
      table.timestamps
    end

    add_index :users, :email, unique: true
    add_check_constraint :users, "role IN ('admin', 'stockkeeper')", name: "users_supported_role"
    add_check_constraint :users, "role <> 'stockkeeper' OR warehouse_id IS NOT NULL", name: "users_stockkeeper_warehouse"
  end
end
