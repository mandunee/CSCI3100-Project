class ChatRoomsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_chat_room, only: [:show, :destroy, :mark_read, :reserve_item, :release_item, :mark_sold]

  def index
    @chat_rooms = current_user.inbox_chat_rooms
  end

  def unread_snapshot
    chat_rooms = current_user.inbox_chat_rooms
    room_counts = chat_rooms.each_with_object({}) do |chat_room, counts|
      counts[chat_room.id] = chat_room.unread_count_for(current_user)
    end

    render json: {
      user_id: current_user.id,
      unread_total: current_user.total_unread_count,
      chat_rooms: room_counts,
      inbox_room_ids: chat_rooms.pluck(:id).join(","),
      inbox_panel_html: render_to_string(
        partial: "chat_rooms/inbox_panel",
        formats: [:html],
        locals: { user: current_user, chat_rooms: chat_rooms }
      )
    }
  end

  def create
    @item = Item.find(params[:item_id])

    if @item.user_id == current_user.id
      return redirect_to root_path, alert: "You cannot message yourself."
    end

    @chat_room = ChatRoom.find_by(item: @item, buyer: current_user, seller: @item.user)

    unless @chat_room
      @chat_room = ChatRoom.create(item: @item, buyer: current_user, seller: @item.user)
      unless @chat_room.persisted?
        return redirect_to chat_rooms_path, alert: "Unable to create chat room."
      end

      [ @chat_room.buyer, @chat_room.seller ].uniq.each do |user|
        @chat_room.broadcast_inbox_panel_for!(user)
      end
    end

    redirect_to @chat_room
  end

  def show
    unless @chat_room.participant?(current_user)
      redirect_to root_path, alert: "You are not authorized to view this chat."
      return
    end

    @chat_room.mark_read_for!(current_user) unless prefetch_request?

    @chat_rooms = current_user.inbox_chat_rooms
    @message = Message.new
  end

  def destroy
    if @chat_room.participant?(current_user)
      participants = [ @chat_room.buyer, @chat_room.seller ].uniq
      @chat_room.destroy
      participants.each do |user|
        @chat_room.broadcast_inbox_panel_for!(user)
      end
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

  def reserve_item
    return unless require_seller!

    transition_item_status(
      expected_status: "Available",
      attrs: { status: "Reserved", reserved_at: Time.current },
      success_notice: "Item reserved for this buyer.",
      failure_alert: ->(item) { "Item is currently #{item.status.to_s.downcase}." }
    )
  end

  def release_item
    return unless require_seller!

    transition_item_status(
      expected_status: "Reserved",
      attrs: { status: "Available", reserved_at: nil },
      success_notice: "Reservation released. Item is available again.",
      failure_alert: "Only reserved items can be released."
    )
  end

  def mark_sold
    return unless require_seller!

    transition_item_status(
      expected_status: "Reserved",
      attrs: { status: "Sold", reserved_at: nil },
      success_notice: "Item marked as sold. This cannot be undone.",
      failure_alert: "Only reserved items can be marked sold."
    )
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

  def require_seller!
    return true if @chat_room.seller_id == current_user.id

    redirect_to @chat_room, alert: "Only the seller can update item status."
    false
  end

  def transition_item_status(expected_status:, attrs:, success_notice:, failure_alert:)
    item = @chat_room.item

    if item.status == expected_status
      item.update!(attrs)
      redirect_to @chat_room, notice: success_notice
      return
    end

    alert_message = failure_alert.respond_to?(:call) ? failure_alert.call(item) : failure_alert
    redirect_to @chat_room, alert: alert_message
  end
end
