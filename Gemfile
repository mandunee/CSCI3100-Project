source "https://rubygems.org"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.2"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 5.0"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

gem "devise", "~> 5.0"
gem "redis", "~> 5.4"
gem "sidekiq", "~> 7.0"
gem "sidekiq-cron", "~> 1.12"
gem "importmap-rails", "~> 2.2"
gem "turbo-rails", "~> 2.0"
gem "stimulus-rails", "~> 1.3"
gem 'pg_search'
gem "image_processing", "~> 1.2"
gem "cloudinary"

gem "dotenv-rails", groups: [:development, :test]

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "rspec-rails", "~> 6.1.0"
  gem "cucumber-rails", require: false
  gem "database_cleaner"
  gem "simplecov", require: false
end

group :test do
  gem "capybara"
  gem "selenium-webdriver", "~> 4.41"
end