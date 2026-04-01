class ChatChannel < ApplicationCable::Channel
  def subscribed
    # Stream from a specific room based on the params passed from Javascript
    stream_from "chat_room_#{params[:chat_room_id]}"
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
