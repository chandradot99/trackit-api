# TrackIt API — Claude Code Context

> Backend for TrackIt: subscription tracker + expense intelligence app for India.

## What this app does

Scans users' Gmail for subscription emails + parses bank statement PDFs via Google Gemini Flash. Stores subscriptions/expenses, runs an insights engine to detect unused/duplicate/overpriced subscriptions, sends push notifications via Firebase FCM. Mobile app (React Native) is the primary client.

## Tech stack

- Ruby 3.3.9 / Rails 8.0.2 (API mode)
- PostgreSQL 16 (Docker) / Redis 7 (Docker)
- Devise + devise-jwt for auth (JTI matcher revocation)
- Sidekiq + sidekiq-cron for background jobs
- Gemini Flash 1.5 via REST for AI parsing
- Firebase FCM for push notifications (later)
- Rails 7+ built-in `encrypts` for sensitive fields (Gmail refresh tokens)
- RSpec + FactoryBot + VCR for tests

## Locked technical decisions

These are foundational and **should not be revisited without explicit user discussion**:

1. **UUID primary keys** — configured in `config/initializers/generators.rb`. Postgres 13+ `gen_random_uuid()` is built-in, no extension required.
2. **Devise + devise-jwt** for auth — `:jwt_authenticatable` with JTI matcher in `User`. JWT secret from `DEVISE_JWT_SECRET_KEY` env var. 30-day expiry.
3. **snake_case API responses** — no transformation middleware. Use plain Ruby keys (`service_name`, not `serviceName`). Matches Stripe/Razorpay/Plaid convention.
4. **RSpec** for tests — `spec/` directory. `test/` was deleted. Use FactoryBot for factories, VCR for Gmail/Gemini HTTP recording.
5. **`/api/v1/` URL prefix** — controllers live under `app/controllers/api/v1/`. **Note:** Devise routes are NOT inside `namespace :api, :v1` (that creates an `:api_v1_user` scope and breaks the `current_user` helper). Instead, `devise_for :users` is at the top level with `path: "api/v1/auth"` — URLs are identical, scope stays `:user`, helper stays `current_user`. New authenticated resources DO go inside `namespace :api do namespace :v1 do`, inheriting from `Api::V1::BaseController`.
6. **Sidekiq + Redis** for background jobs (NOT Solid Queue). `ApplicationJob` uses `:sidekiq` adapter. Web UI mounted at `/sidekiq` in development.
7. **Plain Rails `as_json`** for serialization — no Blueprinter/jsonapi-serializer/Alba gem. Use private helper methods in controllers. If repetition becomes painful around endpoint #5+, revisit with Alba.
8. **Rails built-in `encrypts`** for sensitive fields (NOT `attr_encrypted` — it's unmaintained). Keys via env vars in `.env` for dev, Rails credentials for prod.

## Project layout

```
app/
  controllers/
    application_controller.rb     # ActionController::API base
    api/v1/
      base_controller.rb          # base for authenticated endpoints (before_action :authenticate_user!)
      auth/
        registrations_controller.rb  # POST /api/v1/auth/signup — overrides respond_with for JSON
        sessions_controller.rb       # POST /api/v1/auth/login, DELETE /api/v1/auth/logout
                                     # — manual auth in #create (Warden scope quirk),
                                     #   custom #destroy that skips verify_signed_out_user
  models/
    user.rb                       # Devise + JTI matcher
  services/                       # business logic (TBD: Gmail::SyncService, AiParserService, InsightsEngine)
  jobs/                           # Sidekiq workers (TBD)

config/
  routes.rb                       # all routes under namespace :api, :v1
  database.yml                    # reads DB_HOST/PORT/USERNAME/PASSWORD from env
  sidekiq.yml                     # concurrency + queues (critical/default/low)
  initializers/
    generators.rb                 # UUID primary/foreign keys by default
    devise.rb                     # JWT config block at bottom
    sidekiq.rb                    # Redis config + queue adapter
    active_record_encryption.rb   # encryption keys from env

spec/
  rails_helper.rb                 # FactoryBot syntax + VCR config
  factories/
  vcr_cassettes/                  # recorded HTTP for Gmail/Gemini

docker-compose.yml                # Postgres + Redis (named: trackit_postgres, trackit_redis)
.env                              # gitignored — see README for required keys
```

## Common commands

```bash
# Start dependencies
docker compose up -d

# Run server
bin/rails s

# Run Sidekiq worker
bundle exec sidekiq

# Run tests
bundle exec rspec

# DB
bin/rails db:create db:migrate
bin/rails db:rollback

# Routes
bin/rails routes -g api

# Console
bin/rails c
```

## Auth flow

Signup/login both return a `User` JSON body **and** a JWT in the `Authorization: Bearer <token>` response header. The mobile app stores the token in MMKV and sends it as `Authorization: Bearer <token>` on every subsequent request.

JWT revocation uses the JTI matcher strategy — each user has a unique `jti` column; logging out updates the column, invalidating all prior tokens. `Devise::JWT::RevocationStrategies::JTIMatcher` is included in `User`. JWT lifespan is 30 days (`config/initializers/devise.rb`).

**Verified endpoints (smoke-tested 2026-05-11):**

| Method | Path | Result |
|---|---|---|
| POST | `/api/v1/auth/signup` | 201 + user JSON + JWT in `Authorization` header |
| POST | `/api/v1/auth/login` | 200 + user JSON + JWT in `Authorization` header |
| DELETE | `/api/v1/auth/logout` | 204 (with valid token) / 401 (without) |
| POST | `/api/v1/auth/login` (wrong pw) | 401 `{"error":"Invalid email or password"}` |

## Session middleware (important)

`config/application.rb` re-adds `ActionDispatch::Cookies` + `CookieStore` session middleware even though `api_only = true`. **Don't remove it** — Devise/Warden writes the user to a session during `sign_in` and crashes with `DisabledSessionError` if the session middleware is absent. JWT is the real auth mechanism; the session is effectively a no-op (no app code reads `session[]`).

## What's NOT done yet (Phase 1 MVP roadmap)

In order of next steps:

1. **GmailAccount model** + Gmail OAuth flow (`Gmail::AuthService`)
2. **Gmail sync** (`Gmail::SyncService`, `Sidekiq` job, 6-hour cron)
3. **AI parser** (`AiParserService` — Gemini Flash REST call)
4. **Email parser** (subscription event extraction, bank statement transaction extraction)
5. **Subscription model + CRUD** endpoints (`/api/v1/subscriptions`)
6. **Expense model** + bank statement integration
7. **Insights engine** — unused, duplicate, plan optimizer, trial detector
8. **Token expiry check job** (daily cron, 6-day proactive warning for unverified Google app's 7-day refresh token expiry)
9. **FCM push notifications** (`NotificationService`)
10. **Dashboard endpoint** aggregating subscriptions + upcoming renewals + insights

## Things to know

- **API-only mode** — no views, no flash, no session middleware. Devise initializer has `config.navigational_formats = []`.
- **`solid_cache` is kept** (DB-backed cache). `solid_queue` was removed in favor of Sidekiq.
- **`solid_queue` artifacts deleted**: `config/queue.yml`, `config/recurring.yml`, `db/queue_schema.rb`, `bin/jobs`. Don't recreate these.
- **Google OAuth unverified app limits** (per PRD): 100 user cap, refresh tokens expire every 7 days. Phase 1 ships with Day-6 proactive reconnect notification.
- **All amounts in INR**. India-first product.

## When the user asks for changes that conflict with locked decisions

Surface the conflict explicitly. Do not silently change a locked decision. Example: if asked to "switch to JSON:API format," remind them we chose plain `as_json` and ask for confirmation before swapping.
