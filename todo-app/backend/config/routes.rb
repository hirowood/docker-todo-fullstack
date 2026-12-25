Rails.application.routes.draw do
  # API routes
  namespace :api do
    namespace :v1 do
      resources :todos
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Root route for API info
  root to: proc { [200, {}, ["Todo API is running"]] }
end
