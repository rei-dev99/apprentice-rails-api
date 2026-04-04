Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  resources :health, only: :index
  resources :todos
  namespace "api" do
    resources :users, only: %i[index create]
    post "login", to: "authentication#login"
  end
end
