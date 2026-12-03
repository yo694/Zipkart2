class VendorPolicy < ApplicationPolicy

  def home?
    user.present? && user.vendor.present?
  end

  def new?
    user.present? && user.vendor.nil?
  end

  def create?
    user.present? && user.vendor.nil?
  end

  def edit?
    user.present? && user.vendor&.persisted?
  end
  
  def update?
    user.present? && user.vendor&.persisted?
  end

  def show?
    user.present? && user.vendor&.persisted?
  end

  def preview?
    user.present? && user.vendor&.persisted?
  end
end