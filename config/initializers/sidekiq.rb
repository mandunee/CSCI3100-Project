redis_config = { 
  url: ENV.fetch("REDIS_URL", "redis://localhost:6379/1"),
  ssl_params: { verify_mode: OpenSSL::SSL::VERIFY_NONE }
}

Sidekiq.configure_server do |config|
  config.redis = redis_config
  
  config.on(:startup) do
    schedule = {
      "expire_reservations" => {
        "cron"  => "0 * * * *",
        "class" => "ExpireReservationsJob"
      },
      "weekly_digest" => {
        "cron"  => "0 0 * * 0",
        "class" => "WeeklyDigestJob"
      }
    }
    Sidekiq::Cron::Job.load_from_hash!(schedule)
  end
end

Sidekiq.configure_client do |config|
  config.redis = redis_config
end