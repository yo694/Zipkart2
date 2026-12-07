class VendorsController < ApplicationController
  before_action :authenticate_user!
  before_action :check_existing_vendor, only: [:new, :create]
  before_action :set_vendor, only: [:edit, :update]
  before_action :authorize_resource
  before_action :prepare_vendor, only: [:new, :create]

  def home
  end

  def new
  end

  def create
    if @vendor.save
      AdminMailer.with(vendor_id: @vendor.id).vendor_registered.deliver_now
      redirect_to vendor_home_path, notice: "Vendor Registered Successfully!!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end
  
  def show
  @vendor = current_user.vendor
  fresh_when(@vendor)
  end

  def update
    if @vendor.update(vendor_params)
      redirect_to @vendor, notice: "Documents updated successfully"
    else
      @vendor.documents.each do |document|
        Rails.logger.debug "FILE: #{document.filename} | TYPE: #{document.content_type}"
      end
      Rails.logger.debug "VENDOR ERRORS: #{@vendor.errors.full_messages}"
      render :edit, status: :unprocessable_entity
    end
  end


  private

  def prepare_vendor
    if action_name == "create"
      @vendor = current_user.build_vendor(vendor_params)
    else
      @vendor = current_user.build_vendor
    end
  end

  def set_vendor
    @vendor = current_user.vendor
  end


  def authorization_resource
    Vendor
  end

  def vendor_params
    params.require(:vendor).permit(
      :bussiness_name,
      :bussiness_description,
      :gst_id,
      documents: []
    )
  end

  def check_existing_vendor
    if current_user.vendor.present?
      redirect_to vendor_home_path, alert: "You are already registered as a vendor"
    end
  end
end
