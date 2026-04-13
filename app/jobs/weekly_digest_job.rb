class WeeklyDigestJob < ApplicationJob
  queue_as :mailers

  def perform
    User.includes(:college, :buyer_chat_rooms, :seller_chat_rooms, :items).find_each do |user|
      next unless digest_has_content?(user)

      DigestMailer.weekly_digest(user).deliver_now
    end
  end

  private

  def digest_has_content?(user)
    has_unread_messages?(user) || user.items.any? || new_college_items_exist?(user)
  end

  def has_unread_messages?(user)
    user.buyer_chat_rooms.any? { |r| r.unread_count_buyer > 0 } ||
      user.seller_chat_rooms.any? { |r| r.unread_count_seller > 0 }
  end

  def new_college_items_exist?(user)
    Item.where(college: user.college)
        .where.not(user: user)
        .where(created_at: 1.week.ago..Time.current)
        .where(status: "Available")
        .exists?
  end
end
