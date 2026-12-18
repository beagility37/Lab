Rails.application.routes.draw do
  root "pages#home"
  get "about", to: "pages#about", as: :about
  get "contact", to: "pages#contact", as: :contact
  get "up", to: "rails/health#show", as: :rails_health_check

  resources :products
  resources :warehouses
  resources :stock_items
end
