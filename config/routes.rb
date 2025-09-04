Rails.application.routes.draw do
  get "reviews/index"
  get "reviews/show"
  get "reviews/new"
  get "reviews/create"

  # Root route
  root "stocks#index"

  # RESTful routes
  resources :stocks do
    resources :reviews, only: [ :index, :show, :new, :create ]
    member do
      get :low_stock_alert
    end
    collection do
      get :search
      get :low_stock
    end
  end

  resources :reviews, only: [ :index, :show, :new, :create ]

  resources :recipes, only: [ :index, :show, :new, :create ] do
    member do
      get :ingredients
    end
  end

  resources :kitchens, only: [ :index, :show ] do
    member do
      get :stock_summary
    end
  end

  resources :ingredients, only: [ :index, :show ]
  resources :stock_batches, only: [ :index, :show, :new, :create ]

  # Custom API endpoints
  namespace :api do
    namespace :v1 do
      get "stocks/index"
      get "stocks/show"
      get "stocks/statistics"
      resources :stocks, only: [ :index, :show ] do
        collection do
          get :statistics
        end
      end
    end
  end
end
