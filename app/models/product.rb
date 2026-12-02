class Product < ApplicationRecord
  belongs_to :vendor

  has_many :product_variants, dependent: :destroy
  has_many :feedbacks, as: :feedbackable, dependent: :destroy
  accepts_nested_attributes_for :product_variants, allow_destroy: true
  has_many_attached :images

  ALLOWED_TYPES = %w[
    image/png
    image/jpeg
  ].freeze

  validate :acceptable_images

  validates :product_name, presence: true
  validates :description, presence: true

  scope :by_vendor, ->(vendor_id) {
    where(vendor_id: vendor_id)
  }

  scope :in_stock, -> {
    joins(:product_variants)
      .where("product_variants.available_qty > 0")
      .distinct
  }

  scope :within_price, ->(min_price, max_price) {
    joins(:product_variants)
      .where(product_variants: { price: min_price..max_price })
      .distinct
  }

  private

  def acceptable_images
    return unless images.attached?

    images.each do |image|
      unless ALLOWED_TYPES.include?(image.content_type)
        errors.add(:images, "must be PNG, JPG, JPEG, or WEBP")
      end
    end
  end
end
