class Api::V1::ProductsController < Api::V1::BaseController

  before_action :set_product, only: [:show, :update, :destroy]

  def index
    authorize Product, :index?

    @products = policy_scope(Product)
                .page(params[:page])
                .per(10)

    render json: {
      data: @products.as_json(
        only: [:id, :product_name, :description]
      ),
      message: "Products fetched successfully"
    }, status: :ok
  end

  def show
    authorize @product

    render json: {
      data: @product.as_json(
        only: [:id, :product_name, :description]
      )
    }, status: :ok
  end

  def create
    authorize Product, :create?

    @product = current_user.vendor.products.build(product_params)

    if @product.save
      render json: {
        message: "Product created successfully",
        data: @product
      }, status: :created
    else
      render_validation_errors(@product)
    end
  end

  def update
    authorize @product

    if @product.update(product_params)
      render json: {
        message: "Product updated successfully",
        data: @product
      }, status: :ok
    else
      render_validation_errors(@product)
    end
  end

  def destroy
    authorize @product

    @product.destroy
    render json: {
      message: "Product deleted successfully"
    }, status: :ok

  end

  private

  def set_product
    @product = if current_user.vendor.present?
                 current_user.vendor.products.find(params[:id])
               else
                 Product.find(params[:id])
               end
  end

  def product_params
    params.require(:product).permit(
      :product_name,
      :description,
      images: [],
      product_variants_attributes: [
        :id,
        :colour,
        :size,
        :model,
        :price,
        :total_qty,
        :available_qty,
        :_destroy
      ]
    )
  end

end
