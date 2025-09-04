Rails.application.routes.draw do
  # Root route
  root 'stocks#index'

  # RESTful routes
  resources :stocks do
    resources :reviews, only: %i[index show new create]
    member do
      get :low_stock_alert
    end
    collection do
      get :search
      get :low_stock
    end
  end
  resources :recipes, only: %i[index show new create] do
    member do
      get :ingredients
    end
  end

  resources :kitchens, only: %i[index show] do
    member do
      get :stock_summary
    end
  end

  resources :ingredients, only: %i[index show]
  resources :stock_batches, only: %i[index show new create]

  # Custom API endpoints
  namespace :api do
    namespace :v1 do
      resources :stocks, only: %i[index show] do
        collection do
          get :statistics
        end
      end
    end
  end
end
