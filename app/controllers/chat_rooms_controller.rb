class ChatRoomsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_chat_room, only: [:show, :destroy, :mark_read]

  def index
    # We load both where the user is a buyer AND a seller
    @chat_rooms = current_user.buyer_chat_rooms.or(current_user.seller_chat_rooms).includes(:item)
  end

  def unread_snapshot
    chat_rooms = current_user.buyer_chat_rooms.or(current_user.seller_chat_rooms)
    room_counts = chat_rooms.each_with_object({}) do |chat_room, counts|
      counts[chat_room.id] = chat_room.unread_count_for(current_user)
    end

    render json: {
      user_id: current_user.id,
      unread_total: current_user.total_unread_count,
      chat_rooms: room_counts
    }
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
      unless @chat_room.persisted?
        return redirect_to chat_rooms_path, alert: "Unable to create chat room."
      end
    end
    
    redirect_to @chat_room
  end

  def show
    # Security: Ensure only the buyer or seller can view the room
    unless @chat_room.participant?(current_user)
      redirect_to root_path, alert: "You are not authorized to view this chat."
      return
    end

    @chat_room.mark_read_for!(current_user) unless prefetch_request?

    @chat_rooms = current_user.buyer_chat_rooms
      .or(current_user.seller_chat_rooms)
      .includes(:item, :buyer, :seller)
      .order(updated_at: :desc)
    
    @message = Message.new
  end

  def destroy
    # Security: Only allow participants to delete the chat room
    if @chat_room.participant?(current_user)
      @chat_room.destroy
      redirect_to chat_rooms_path, notice: "Chat room got successfully deleted."
    else
      redirect_to root_path, alert: "You are not authorized to delete this chat."
    end
  end

  def mark_read
    unless @chat_room.participant?(current_user)
      head :forbidden
      return
    end

    @chat_room.mark_read_for!(current_user)
    head :ok
  end

  private

  def set_chat_room
    @chat_room = ChatRoom.includes(:messages).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to chat_rooms_path, alert: "This chat room no longer exists."
  end

  def prefetch_request?
    [ request.headers["Purpose"], request.headers["Sec-Purpose"], request.headers["X-Moz"] ].compact.any? do |value|
      value.to_s.include?("prefetch")
    end
  end
end
