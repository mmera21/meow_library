Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  devise_for :users

  root "products#index"
  get "search", to: "products#search", as: :search
  resources :products, only: %i[index show]
  resources :categories, only: %i[show]
  get "pages/:slug", to: "pages#show", as: :page

  resource :cart, only: %i[show]
  resources :cart_items, only: %i[create update destroy]
    resources :orders, only: %i[index show new create] do
    member do
      post :pay
      get :success
    end
  end
  patch "checkout/address", to: "orders#update_address", as: :checkout_address

  get "up" => "rails/health#show", as: :rails_health_check
end