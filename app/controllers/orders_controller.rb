
class OrdersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_order, only: [:show]
  before_action :authorize_resource

  def index
    @orders = policy_scope(Order).order(created_at: :desc)

    if params[:search].present?
      search = params[:search].strip
       if search.match?(/\A\d+\z/)
        @orders = @orders.where(id: search)
      else
        @orders = @orders.where(status: search.downcase)
      end
    end

   @orders = @orders .page(params[:page]).per(10)
  end

  def show
  end
  
  def create
    @order = PlaceOrderService.new(current_user).call
    redirect_to @order, notice: "Order placed successfully!"
  
  rescue PlaceOrderService::CartNotFoundError => e
    redirect_to products_path, alert: e.message

  rescue PlaceOrderService::EmptyCartError => e
    redirect_to products_path, alert: e.message

  rescue PlaceOrderService::InsufficientStockError => e
    redirect_to products_path, alert: e.message

  rescue ActiveRecord::RecordInvalid
    redirect_to products_path, alert: "Order could not be placed. Please try again."
  end

  private

  def set_order
    @order = current_user.orders.find(params[:id])
  end

  def authorization_resource
    if action_name == "show"
      @order
    else
      Order
    end
  end
end
