class ChatChannel < ApplicationCable::Channel
  def subscribed
    @chat_room_id = params[:chat_room_id].to_s

    # Verify user is a participant in the chat room
    chat_room = ChatRoom.find_by(id: @chat_room_id)
    unless chat_room&.participant?(current_user)
      reject
      return
    end

    # Stream from a specific room based on the params passed from Javascript
    stream_from "chat_room_#{@chat_room_id}"
    if respond_to?(:current_user) && current_user
      self.class.mark_viewing!(@chat_room_id, current_user.id)
    end
  end

  def unsubscribed
    clear_viewing_state!
  end

  def leave_room
    clear_viewing_state!
  end

  def clear_viewing_state!
    return unless @chat_room_id.present?
    return unless respond_to?(:current_user) && current_user

    self.class.unmark_viewing!(@chat_room_id, current_user.id)
  end

  def self.user_viewing_room?(chat_room_id, user_id)
    redis.get(viewer_key(chat_room_id, user_id)).to_i.positive?
  rescue Redis::CannotConnectError
    false
  end

  def self.mark_viewing!(chat_room_id, user_id)
    key = viewer_key(chat_room_id, user_id)
    redis.incr(key)
    redis.expire(key, 120)
  rescue Redis::CannotConnectError
    nil
  end

  def self.unmark_viewing!(chat_room_id, user_id)
    key = viewer_key(chat_room_id, user_id)
    count = redis.decr(key)
    redis.del(key) if count <= 0
  rescue Redis::CannotConnectError
    nil
  end

  def self.redis
    @redis ||= Redis.new(url: ActionCable.server.config.cable[:url] || ENV.fetch("REDIS_URL", "redis://localhost:6379/1"), ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE })
  end

  def self.viewer_key(chat_room_id, user_id)
    "chat_room_#{chat_room_id}_viewer_#{user_id}"
  end
end
