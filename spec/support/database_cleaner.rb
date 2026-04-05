RSpec.configure do |config|
  config.before(:suite) do
    DatabaseCleaner.strategy = :transaction
    DatabaseCleaner.clean_with(:truncation)
  end

  config.around(:each) do |example|
    DatabaseCleaner.cleaning do
      example.run
    end
    begin
      Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/1")).flushdb
    rescue Redis::CannotConnectError
      # Redis not available in this environment, skip flush
    end
  end
end
