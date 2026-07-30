source "https://rubygems.org"

gem "rails", "~> 8.1.3"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"

gem "tzinfo-data", platforms: %i[ windows jruby ]

# Caching (DB-backed, Rails 8 default)
gem "solid_cache"

# Authentication
gem "devise"
gem "devise-jwt"

# Background jobs
gem "sidekiq", "~> 7.3"
gem "sidekiq-cron"

# CORS
gem "rack-cors"

# Boot perf
gem "bootsnap", require: false

# Env vars
gem "dotenv-rails", groups: [:development, :test]

# Deployment (deferred)
gem "kamal", require: false
gem "thruster", require: false

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false

  gem "rspec-rails", "~> 7.0"
  gem "factory_bot_rails"
  gem "faker"
  gem "webmock"
  gem "vcr"
end
