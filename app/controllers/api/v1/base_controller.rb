class Api::V1::BaseController < ActionController::API

  include Pundit::Authorization
  include Pagy::Backend

  before_action :authenticate_api_user!

  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "Resource not found" },
           status: :not_found
  end

  rescue_from Pundit::NotAuthorizedError do
    render json: { error: "Access denied" },
           status: :forbidden
  end

  attr_reader :current_user

  private

  def authenticate_api_user!
    token = request.headers["Authorization"]&.split(" ")&.last

    return unauthorized unless token

    payload = JWT.decode(
      token,
      Rails.application.secret_key_base,
      true,
      { algorithm: "HS256" }
    ).first

    @current_user = User.find(payload["sub"])

  rescue JWT::DecodeError, JWT::ExpiredSignature,
         ActiveRecord::RecordNotFound
    unauthorized
  end

  def pundit_user
    current_user
  end

  def unauthorized
    render json: {
      error: "Invalid or expired token"
    }, status: :unauthorized
  end

  def render_validation_errors(record)
    render json: {
      error: "Validation failed",
      details: record.errors.to_hash
    }, status: :unprocessable_entity
  end

end
