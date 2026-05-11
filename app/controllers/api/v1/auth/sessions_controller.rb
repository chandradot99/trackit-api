module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        respond_to :json

        private

        def respond_with(resource, _opts = {})
          render json: { user: user_payload(resource) }, status: :ok
        end

        def respond_to_on_destroy
          if current_user
            render json: { message: "Logged out" }, status: :ok
          else
            render json: { error: "No active session" }, status: :unauthorized
          end
        end

        def user_payload(user)
          user.as_json(only: [:id, :email, :name, :created_at])
        end
      end
    end
  end
end
