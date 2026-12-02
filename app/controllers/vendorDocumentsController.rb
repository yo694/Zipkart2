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

  private

  def set_document
    @document = current_user.vendor.documents.attachments.find(params[:id])
  end

  def authorization_resource
    current_user.vendor
  end
end
