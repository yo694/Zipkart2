class FeedbackPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    record.user_id == user.id
  end

  def new?
    create?
  end

  def create?
    return false unless user.present?

    if record.feedbackable_type == "Order"
      record.feedbackable&.user_id == user.id
    else
      true
    end
  end

  def edit?
    record.user_id == user.id
  end

  def update?
    edit?
  end

  def destroy?
    record.user_id == user.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user_id: user.id)
    end
  end
end