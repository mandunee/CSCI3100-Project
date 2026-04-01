class ChatRoomsController < ApplicationController
  before_action :authenticate_user!

  def index
    # We load both where the user is a buyer AND a seller
    @chat_rooms = current_user.buyer_chat_rooms.or(current_user.seller_chat_rooms).includes(:item)
  end

  def create
    @item = Item.find(params[:item_id])

    # Prevent users from messaging themselves
    if @item.user_id == current_user.id
      return redirect_to root_path, alert: "You cannot message yourself."
    end
    
    # Check if a chat room already exists for this item and this buyer
    @chat_room = ChatRoom.find_by(item: @item, buyer: current_user, seller: @item.user)
    
    unless @chat_room
      @chat_room = ChatRoom.create(item: @item, buyer: current_user, seller: @item.user)
    end
    
    redirect_to @chat_room
  end

  def show
    @chat_room = ChatRoom.includes(:messages).find(params[:id])
    
    # Security: Ensure only the buyer or seller can view the room
    unless [@chat_room.buyer_id, @chat_room.seller_id].include?(current_user.id)
      redirect_to root_path, alert: "You are not authorized to view this chat."
    end
    
    @message = Message.new
  end

  def destroy
    @chat_room = ChatRoom.find(params[:id])
    
    # Security: Only allow participants to delete the chat room
    if [@chat_room.buyer_id, @chat_room.seller_id].include?(current_user.id)
      @chat_room.destroy
      redirect_to chat_rooms_path, notice: "Chat room got successfully deleted."
    else
      redirect_to root_path, alert: "You are not authorized to delete this chat."
    end
  end
end
