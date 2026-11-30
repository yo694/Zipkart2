class Vendor < ApplicationRecord
  belongs_to :user

  has_many :products, dependent: :destroy
  has_many :feedbacks, as: :feedbackable, dependent: :destroy
  has_many_attached :documents

  validates :bussiness_name, presence: true
  validates :gst_id , presence: true
  validates :user_id, presence: true , uniqueness: true
end
