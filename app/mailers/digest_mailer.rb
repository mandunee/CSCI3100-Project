class DigestMailer < ApplicationMailer
  def weekly_digest(user)
    @user = user
    @unread_buyer_rooms = user.buyer_chat_rooms
                              .where("unread_count_buyer > 0")
                              .includes(:item, :seller)
    @unread_seller_rooms = user.seller_chat_rooms
                               .where("unread_count_seller > 0")
                               .includes(:item, :buyer)
    @listings = user.items.includes(:chat_rooms).order(created_at: :desc)
    @new_college_items = Item.where(college: user.college)
                             .where.not(user: user)
                             .where(created_at: 1.week.ago..Time.current)
                             .where(status: "Available")
                             .includes(:user)
                             .order(created_at: :desc)
                             .limit(5)

    mail(to: user.email, subject: "Your Weekly Marketplace Digest")
  end
end
