class Feedback < ApplicationRecord
  belongs_to :user
  belongs_to :feedbackable, polymorphic: true

  validates :rating, presence: true,
                     inclusion: { in: 1..5 }

  validates :message, presence: true

  validates :user_id, uniqueness: {
    scope: [:feedbackable_type, :feedbackable_id],
    message: "has already submitted feedback"
  }
  
end