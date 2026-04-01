class ChatRoomsController < ApplicationController
  before_action :authenticate_user!

  def index
    # We load both where the user is a buyer AND a seller
    @chat_rooms = current_user.buyer_chat_rooms.or(current_user.seller_chat_rooms).includes(:item)
  end

  def show
    @chat_room = ChatRoom.includes(:messages).find(params[:id])
    
    # Security: Ensure only the buyer or seller can view the room
    unless [@chat_room.buyer_id, @chat_room.seller_id].include?(current_user.id)
      redirect_to root_path, alert: "You are not authorized to view this chat."
    end
    
    @message = Message.new
  end
end
