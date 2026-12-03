class VendorDocumentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_document
  before_action :authorize_resource
  
  def show
    disposition = params[:disposition] == "attachment" ? "attachment" : "inline"
    send_data @document.download,
    filename: @document.filename.to_s,
    type: @document.content_type,
    disposition: disposition
  end

  def preview
    unless @document.representable?
      redirect_to vendor_path, alert: "Preview not available"
      return 
    end

    representation = @document.representation(resize_to_limit: [600,600]).processed

    send_data representation.download,
    filename: representation.filename.to_s,
    type: representation.content_type,
    disposition: "inline"
  end
  


  private

  def set_document
    @document = current_user.vendor.documents.attachments.find(params[:id])
  end

  def authorization_resource
    current_user.vendor
  end
end
