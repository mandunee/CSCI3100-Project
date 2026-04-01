class AppearanceChannel < ApplicationCable::Channel
  def subscribed
    redis = Redis.new(url: ActionCable.server.config.cable[:url] || ENV.fetch("REDIS_URL", "redis://localhost:6379/1"))
    key = "user_#{current_user.id}_online"
    
    count = redis.incr(key)
    if count == 1
      current_user.update!(online: true)
    end
  rescue Redis::CannotConnectError
    current_user.update!(online: true)
  end

  def unsubscribed
    redis = Redis.new(url: ActionCable.server.config.cable[:url] || ENV.fetch("REDIS_URL", "redis://localhost:6379/1"))
    key = "user_#{current_user.id}_online"
    
    count = redis.decr(key)
    if count <= 0
      redis.del(key)
      current_user.update!(online: false)
    end
  rescue Redis::CannotConnectError
    current_user.update!(online: false)
  end
end
