module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        respond_to :json

        # Devise's verify_signed_out_user callback misbehaves in API mode; skip it.
        skip_before_action :verify_signed_out_user, only: :destroy

        # Authenticate manually — Warden's scope detection with namespaced
        # devise_for doesn't pick up our `user` param key reliably.
        def create
          user = User.find_by(email: params.dig(:user, :email))

          if user&.valid_password?(params.dig(:user, :password))
            sign_in(user, store: false)
            render json: { user: user_payload(user) }, status: :ok
          else
            render json: { error: "Invalid email or password" }, status: :unauthorized
          end
        end

        # Logout — warden-jwt's revocation middleware updates the user's JTI when
        # the request matches `revocation_requests` in the Devise initializer.
        def destroy
          if current_user
            sign_out(current_user)
            head :no_content
          else
            render json: { error: "Not signed in" }, status: :unauthorized
          end
        end

        private

        def user_payload(user)
          user.as_json(only: [:id, :email, :name, :created_at])
        end
      end
    end
  end
end
