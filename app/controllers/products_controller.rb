class ProductsController < ApplicationController
  before_action :authenticate_user!

  before_action :set_product, only: [:show, :edit, :update, :destroy , :remove_image]
  before_action :prepare_product, only: [:new, :create]
  before_action :authorize_resource

  def index
    
    @products = policy_scope(Product)
    if params[:search].present?
      search = params[:search].strip
      search = "%#{Product.sanitize_sql_like(params[:search])}%"
      @products = @products.where("product_name LIKE ?", search)
   end

  @product_count,@cache_timestamp = Rails.cache.fetch(
    ["product_counts", current_user.id, params[:search]],expires_in: 1.minutes) do
     [ @products.count,Time.current]
    end

    @products = @products.page(params[:page]).per(10)

    respond_to do |format|
      format.html
      format.json do
        render json: @products.as_json(
          only: [:id, :product_name, :description]
        )
      end
    end
  end


  def show
    respond_to do |format|
      format.html
      format.json do
        render json: @product.as_json(
          only: [:id, :product_name, :description]
          )
        end
    end
  end

  def new
    @product.product_variants.build
  end

  def create
    @product.assign_attributes(product_params)
    @product.vendor = current_user.vendor

    if @product.save
      redirect_to @product, notice: "Product created successfully"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Product updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to products_path, notice: "Product deleted successfully"
  end

  def remove_image
    image = @product.images.find(params[:image_id])
    image.purge
    redirect_to edit_product_path(@product), notice: "Image removed successfully"
  end

  private

  def prepare_product
    @product = Product.new
  end

  def authorization_resource
    if action_name == "index"
      Product
    else
      @product
    end
  end

  def set_product
    if current_user.vendor
      @product = current_user.vendor.products.find(params[:id])
    else
      @product = Product.find(params[:id])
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
