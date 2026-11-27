class CreateFeedbacks < ActiveRecord::Migration[7.1]
  def change
    create_table :feedbacks do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :rating
      t.text :message
      t.references :feedbackable, polymorphic: true, null: false

      t.timestamps
    end
  end
end
