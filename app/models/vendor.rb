class Vendor < ApplicationRecord
  belongs_to :user

  has_many :products, dependent: :destroy
  has_many :feedbacks, as: :feedbackable, dependent: :destroy
  has_many_attached :documents

  ALLOWED_TYPES = %w[
    application/pdf
    application/msword
    application/vnd.openxmlformats-officedocument.wordprocessingml.document
    application/vnd.ms-excel
    application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
    image/png
  ].freeze

  validate :acceptable_documents

  validates :bussiness_name, presence: true
  validates :gst_id, presence: true
  validates :user_id, presence: true, uniqueness: true

  private

  def acceptable_documents
    return unless documents.attached?

    documents.each do |document|
      unless ALLOWED_TYPES.include?(document.content_type)
        errors.add(:documents, "must be PDF, DOC, DOCX, XLS, or XLSX")
      end
    end
  end
end
