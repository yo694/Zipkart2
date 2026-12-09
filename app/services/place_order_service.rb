class PlaceOrderService
  class CartNotFoundError < StandardError; end
  class EmptyCartError < StandardError; end
  class InsufficientStockError < StandardError; end

  def initialize(user)
    @user = user
  end

  def call
    ActiveRecord::Base.transaction do

      @cart = @user.cart

      raise CartNotFoundError, "Cart not found" unless @cart

      @cart_items = @cart.cart_items.order(:product_variant_id)

      raise EmptyCartError, "Your cart is empty" if @cart_items.empty?

      total_amount = @cart_items.sum do |item|
        item.price * item.qty
      end

      order_items_attributes = @cart_items.map do |item|

        variant = ProductVariant.find(item.product_variant_id)

        updated_rows = ProductVariant
          .where(id: item.product_variant_id)
          .where("available_qty >= ?", item.qty)
          .update_all(["available_qty = available_qty - ?", item.qty])

        if updated_rows.zero?
          raise InsufficientStockError,
                "Insufficient stock for #{variant.product.product_name}"
        end

        {
          product_variant_id: variant.id,
          qty: item.qty,
          price: item.price
        }
      end

      @order = @user.orders.create!(
        total_amount: total_amount,
        status: :pending,
        order_items_attributes: order_items_attributes
      )

      invoice_path = Rails.root.join("tmp/sample_invoice.pdf")
      File.open(invoice_path) do |file|
        @order.invoice.attach(
          io: StringIO.new(file.read),
          filename: "invoice.pdf",
          content_type: "application/pdf"
        )
      end

      @cart.destroy!

    end

    OrderMailer.with(order_id: @order.id)
               .order_confirmation.deliver_now
               
    WebhookService.call(
      event: "order.created",
      data: {
      order_id: @order.id,
      customer_id: @order.user_id,
      total_amount: @order.total_amount,
      status: @order.status
  }
)          
    @order
  end
end
