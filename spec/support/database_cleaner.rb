RSpec.configure do |config|
  config.before(:suite) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.clean_with(:truncation)
  end

  config.around(:each) do |example|
    DatabaseCleaner.cleaning do
      example.run
    end
    # Only flush Redis in test environment and safe test databases
    next unless Rails.env.test?
    redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/1")
    safe_test_redis = redis_url.include?("/1") || redis_url.downcase.include?("test")
    next unless safe_test_redis
    begin
      Redis.new(url: redis_url).flushdb
    rescue Redis::CannotConnectError
      # Redis not available in this environment, skip flush
    end
  end
end
