class FeedbacksController < ApplicationController
  before_action :authenticate_user!

  before_action :set_feedback, only: [:show, :edit, :update, :destroy]
  before_action :prepare_feedback, only: [:new, :create]
  before_action :authorize_resource

  def index
    @feedbacks = policy_scope(Feedback)
    if params[:search].present?
      search = "%#{Feedback.sanitize_sql_like(params[:search].strip)}%"
      @feedbacks = @feedbacks.where( "message LIKE ? OR feedbackable_type LIKE ?",
      search,
      search
      )
    end
    @feedbacks = @feedbacks.order(created_at: :desc).page(params[:page]).per(10)
  end

  def show
  end

  def new
    @products = Product.all
    @vendors = Vendor.all
    @orders = current_user.orders
  end

  def create
    @feedback.assign_attributes(feedback_params)
    @feedback.user = current_user

    if @feedback.save
      redirect_to feedbacks_path, notice: "Feedback submitted successfully"
    else
        redirect_to new_feedback_path, alert: "Unable to submit feedback. Please try again."
    end
  end

  def edit
  end

  def update
    if @feedback.update(feedback_params)
      redirect_to @feedback, notice: "Feedback updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @feedback.destroy
    redirect_to feedbacks_path, notice: "Feedback deleted successfully"
  end

  private

  def prepare_feedback
    @feedback = Feedback.new

    selection = params.dig(:feedback, :feedbackable)
    return if selection.blank?

    type, id = selection.split("-", 2)
    return unless %w[Product Vendor Order].include?(type)

    record = type.constantize.find_by(id: id)
    @feedback.feedbackable = record if record
  end

  def authorization_resource
    action_name == "index" ? Feedback : @feedback
  end

  def set_feedback
    @feedback = current_user.feedbacks.find(params[:id])
  end

  def feedback_params
    params.require(:feedback).permit(:rating, :message)
  end
end
