class ProductImagesController < ApplicationController
  before_action :set_image

  def show
    send_data @image.download,
      filename: @image.filename.to_s,
      type: @image.content_type,
      disposition: "inline"
  end

  private

  def set_image
    @image = Product.find(params[:product_id]).images.attachments.find(params[:id])
  end
end