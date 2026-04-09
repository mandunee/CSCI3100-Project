class AppearanceChannel < ApplicationCable::Channel
  def subscribed
    count = redis_connection.incr(online_key)
    current_user.update!(online: true) if count == 1
  rescue Redis::CannotConnectError
    current_user.update!(online: true)
  end

  def unsubscribed
    count = redis_connection.decr(online_key)
    if count <= 0
      redis_connection.del(online_key)
      current_user.update!(online: false)
    end
  rescue Redis::CannotConnectError
    current_user.update!(online: false)
  end

  private

  def redis_connection
    @redis_connection ||= Redis.new(url: ActionCable.server.config.cable[:url] || ENV.fetch("REDIS_URL", "redis://localhost:6379/1"), ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE })
  end

  def online_key
    "user_#{current_user.id}_online"
  end
end
