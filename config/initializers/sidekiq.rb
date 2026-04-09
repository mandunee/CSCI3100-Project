redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/1")

redis_config = { 
  url: redis_url,
  ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE }
}

Sidekiq.configure_server do |config|
  config.redis = redis_config

  config.on(:startup) do
    schedule = {
      "expire_reservations" => {
        "cron"  => "0 * * * *",   # every hour
        "class" => "ExpireReservationsJob"
      }
    }
    Sidekiq::Cron::Job.load_from_hash!(schedule)
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end
