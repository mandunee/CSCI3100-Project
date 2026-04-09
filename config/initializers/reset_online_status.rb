Rails.application.config.after_initialize do
  begin
    if ActiveRecord::Base.connection.table_exists?('users') &&
       ActiveRecord::Base.connection.column_exists?(:users, :online)
      User.update_all(online: false)
      
      # Clear local Redis counters to prevent lingering tab-counts blocking reconnects
      redis_url = ActionCable.server.config.cable[:url] || ENV.fetch("REDIS_URL", "redis://localhost:6379/1")
      redis = Redis.new(url: redis_url, ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE })
      
      keys = redis.keys("user_*_online")
      redis.del(*keys) if keys.any?
    end
  rescue ActiveRecord::NoDatabaseError, ActiveRecord::StatementInvalid, Redis::CannotConnectError, StandardError => e
    # Database might not be ready during initial setup, or Redis isn't running
    puts "Skipping online status reset: #{e.message}"
  end
end
