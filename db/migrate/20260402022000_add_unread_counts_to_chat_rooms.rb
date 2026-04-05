class AddUnreadCountsToChatRooms < ActiveRecord::Migration[8.1]
  def change
    add_column :chat_rooms, :unread_count_buyer, :integer, null: false, default: 0
    add_column :chat_rooms, :unread_count_seller, :integer, null: false, default: 0
  end
end
