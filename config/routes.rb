Rails.application.routes.draw do
  root "pages#home"
  get "about", to: "pages#about", as: :about
  get "contact", to: "pages#contact", as: :contact
  get "up", to: "rails/health#show", as: :rails_health_check

  devise_for :users, only: [:sessions]

  resources :products
  resources :warehouses do
    resource :document, only: :show, controller: :warehouse_documents
  end
  resources :stock_items
  get "reports/stock", to: "inventory_reports#stock", as: :stock_report, defaults: { format: :xlsx }
  get "reports/totals", to: "inventory_reports#totals", as: :stock_totals_report, defaults: { format: :xlsx }
  get "reports/products/:id", to: "inventory_reports#product_card", as: :product_card_report, defaults: { format: :docx }
  get "reports/stocktaking", to: "inventory_reports#statement", as: :stocktaking_report, defaults: { format: :docx }
  get "uploads/images/:signed_id/*filename", to: "product_images#show", as: :rails_blob, format: false
end
