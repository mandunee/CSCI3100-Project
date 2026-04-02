class TypingChannel < ApplicationCable::Channel
  def subscribed
    @chat_room = ChatRoom.find(params[:chat_room_id])

    unless [ @chat_room.buyer_id, @chat_room.seller_id ].include?(current_user.id)
      reject
      return
    end

    stream_from stream_name
  rescue ActiveRecord::RecordNotFound
    reject
  end

  def start_typing
    return unless @chat_room

    ActionCable.server.broadcast(stream_name, {
      typing: true,
      user_id: current_user.id,
      user_name: current_user.first_name
    })
  end

  def stop_typing
    return unless @chat_room

    ActionCable.server.broadcast(stream_name, {
      typing: false,
      user_id: current_user.id,
      user_name: current_user.first_name
    })
  end

  def unsubscribed
    stop_typing
  end

  private

  def stream_name
    "typing_room_#{@chat_room.id}"
  end
end
