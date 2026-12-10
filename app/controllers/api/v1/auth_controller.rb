class Api::V1::AuthController < ActionController::API

  def login
    user = User.find_by(email: params[:email])

    if user&.valid_password?(params[:password])
      token = JWT.encode(
        {
          sub: user.id,
          exp: 24.hours.from_now.to_i
        },
        Rails.application.secret_key_base,
        "HS256"
      )

      render json: {
        message: "Login successful",
        token: token,
        user: {
          id: user.id,
          email: user.email
        }
      }, status: :ok
    else
      render json: {
        error: "Invalid email or password"
      }, status: :unauthorized
    end
  end

end
