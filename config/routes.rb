require "sidekiq/web"

Rails.application.routes.draw do
  # Sidekiq Web UI — dev only for now (add basic-auth before exposing in prod)
  mount Sidekiq::Web => "/sidekiq" if Rails.env.development?

  namespace :api do
    namespace :v1 do
      devise_for :users,
                 path: "auth",
                 path_names: {
                   sign_in: "login",
                   sign_out: "logout",
                   registration: "signup"
                 },
                 controllers: {
                   sessions: "api/v1/auth/sessions",
                   registrations: "api/v1/auth/registrations"
                 }
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
