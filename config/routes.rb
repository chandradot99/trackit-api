require "sidekiq/web"

Rails.application.routes.draw do
  # Sidekiq Web UI — dev only for now (add basic-auth before exposing in prod)
  mount Sidekiq::Web => "/sidekiq" if Rails.env.development?

  # Devise routes defined at the top level so the scope stays :user
  # (helpers stay `current_user`, `user_signed_in?`, etc).
  # URLs are still under /api/v1/auth/* via the `path:` option.
  devise_for :users,
             path: "api/v1/auth",
             path_names: {
               sign_in: "login",
               sign_out: "logout",
               registration: "signup"
             },
             controllers: {
               sessions: "api/v1/auth/sessions",
               registrations: "api/v1/auth/registrations"
             }

  namespace :api do
    namespace :v1 do
      # Future authenticated resources go here, inheriting from Api::V1::BaseController
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
