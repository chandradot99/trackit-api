# TrackIt API

> Subscription tracker + expense intelligence for India. Backend API.

TrackIt automatically discovers subscriptions by scanning Gmail and parsing bank statement PDFs, then surfaces insights to help users save money on unused, duplicate, and overpriced subscriptions.

## Tech Stack

- **Ruby** 3.3.9
- **Rails** 8.0.2 (API mode)
- **PostgreSQL** 16 (Docker)
- **Redis** 7 (Docker)
- **Auth** Devise + devise-jwt (JWT, JTI revocation)
- **Background jobs** Sidekiq + sidekiq-cron
- **AI parsing** Google Gemini Flash 1.5 (REST)
- **Push notifications** Firebase FCM
- **Encryption** Rails 7+ built-in `encrypts`
- **Tests** RSpec + FactoryBot + VCR + WebMock

## Prerequisites

- Ruby 3.3.9 (`.ruby-version` pins the version)
- Docker Desktop (for Postgres + Redis)
- Bundler

## Setup

```bash
# 1. Install gems
bundle install

# 2. Start Postgres + Redis
docker compose up -d

# 3. Create database and run migrations
bin/rails db:create db:migrate

# 4. Boot the server
bin/rails s

# 5. (Separate terminal) Boot Sidekiq
bundle exec sidekiq
```

The API will be available at `http://localhost:3000`.

## Environment variables

Copy values into `.env` (gitignored). See `.env` in the repo for required keys:

- `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD` — Postgres
- `REDIS_URL` — Redis connection
- `DEVISE_JWT_SECRET_KEY` — JWT signing secret
- `AR_ENCRYPTION_PRIMARY_KEY`, `AR_ENCRYPTION_DETERMINISTIC_KEY`, `AR_ENCRYPTION_KEY_DERIVATION_SALT` — ActiveRecord encryption (generate via `bin/rails db:encryption:init`)
- `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` — Gmail OAuth (later)
- `GEMINI_API_KEY` — AI parsing (later)
- `FCM_SERVER_KEY` — push notifications (later)

## API

All endpoints live under `/api/v1/`.

### Auth

| Method | Path | Description |
|---|---|---|
| `POST` | `/api/v1/auth/signup` | Create user — returns JWT in `Authorization` header |
| `POST` | `/api/v1/auth/login` | Log in — returns JWT in `Authorization` header |
| `DELETE` | `/api/v1/auth/logout` | Revoke current JWT |

### Tooling

- `GET /up` — health check
- `GET /sidekiq` — Sidekiq Web UI (development only)

## Testing

```bash
bundle exec rspec
```

VCR cassettes for Gmail/Gemini live in `spec/vcr_cassettes/`.

## Project structure

```
app/
  controllers/api/v1/      # versioned API controllers
  models/                  # ActiveRecord models
  services/                # business logic (Gmail sync, AI parser, insights)
  jobs/                    # Sidekiq workers
config/
  initializers/            # devise.rb, sidekiq.rb, active_record_encryption.rb
  routes.rb                # all routes under namespace :api, :v1
spec/
  factories/               # FactoryBot factories
  vcr_cassettes/           # recorded HTTP responses
```

## License

Proprietary.
