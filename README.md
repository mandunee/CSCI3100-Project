# CUHK Second-hand Marketplace SaaS

A Ruby on Rails SaaS marketplace for CUHK students to buy and sell second-hand items (textbooks, electronics, furniture, etc.) with tenant-aware community data (College/Hostel), real-time negotiation chat, fuzzy search, map-based logistics, and background automation.

## Team

- LIM Do-hyun (1155163389, mandunee)
- LEE Jie Yin (1155229677, Kixenon)
- LEE Woojun (1155163391, daniellee375)
- HUI Lap Hang (1155193750, brianlhhui-cmyk)

## Project Snapshot

- Topic: CUHK Second-hand Marketplace SaaS (Course Option B)
- Framework: Rails 8.1 + PostgreSQL + Redis
- Authentication: Devise
- Real-time: ActionCable + Turbo Streams
- Search: PgSearch + typo suggestion (DidYouMean)
- Geolocation: Google Maps JavaScript API + hostel/college coordinates
- Background jobs: Sidekiq + sidekiq-cron
- Image hosting: ActiveStorage (local/test) + Cloudinary (production)
- Testing: RSpec + Cucumber + SimpleCov
- CI: GitHub Actions + Docker Compose

## Development Process

This project was built iteratively from initial setup through feature implementation, hardening, integration, and final bug-fix passes on main.

- Timeline covered: 2026-02-23 to 2026-04-14
- Workflow style: feature branches + pull requests + merge-based integration
- Focus: stable behavior, tested features, and production-ready deployment configuration

## Core Features Implemented

### 1. Authentication and tenant-aware profile

- Devise sign up/sign in/sign out/recoverable flows
- User profile includes first name, last name, email, college, optional hostel
- Validation guards for field lengths and hostel-college compatibility

### 2. Marketplace and item management

- Create, read, update, delete item listings
- Item condition and price validation
- Status lifecycle support (Available, Reserved, Sold)
- Image upload with size/type validation
- Turbo-powered item deletion updates without full page reload

### 3. Search and discovery

- Full-text + trigram fuzzy matching via PgSearch
- Typo suggestion using a title dictionary and `DidYouMean`
- Autocomplete dropdown with Turbo Stream updates
- Sold listings filtered out from marketplace/search results

### 4. Real-time chat and inbox

- Buyer-seller chat rooms bound to items
- Live messaging with ActionCable
- Typing indicator and online/offline presence
- Unread count tracking (per-room and total)
- Mark-as-read endpoint + snapshot sync for resilient unread UI

### 5. Item status workflow for transactions

- Seller-only transition controls in chat context
- Transition path: `Available -> Reserved -> Sold`
- `Reserved -> Available` release flow
- Guardrails against invalid transitions and double booking behavior

### 6. Geolocation and logistics UX

- Item detail page map with marker and route rendering
- Walking route/time estimation from user location or fallback college coordinates
- Hostel/college coordinate-backed defaults for listing location

### 7. Background automation and email

- ExpireReservationsJob: resets stale reservations after 24 hours
- WeeklyDigestJob: summarizes unread activity/listings for users
- DigestMailer: weekly digest email content
- Sidekiq cron schedule in initializer (hourly expiry + weekly digest)

## BDD Coverage (User Stories)

The Cucumber suite covers:

- Authentication
- Home navigation
- Item management and details
- Item image upload validation
- Search and suggestions
- Inbox and chat access control
- Real-time chat behavior
- Typing status
- Online status
- Profile management
- Google map visibility

Feature files are in features/.

## Architecture Notes

- Multi-tenant angle: college/hostel-backed community context across user and listing data
- Data store: PostgreSQL (pg_trgm extension enabled)
- Real-time bus/cache: Redis (ActionCable + Sidekiq + optional cache store)
- Frontend: Rails views + Turbo + Stimulus + importmap
- Time zone: Hong Kong

## Local Development Setup

### Prerequisites

- Ruby 3.4.8
- Bundler
- PostgreSQL 15+
- Redis 7+

### 1. Install dependencies

```bash
bundle install
```

### 2. Configure environment variables

Create a `.env` file (used by `dotenv-rails`) with at least:

```bash
# Database (optional if using local defaults in config/database.yml)
DATABASE_HOST=localhost
DATABASE_USERNAME=<your_pg_user>
DATABASE_PASSWORD=<your_pg_password>

# Redis
REDIS_URL=redis://localhost:6379/1

# Optional email
SENDGRID_API_KEY=
SENDGRID_FROM_EMAIL=

# Optional cloud storage (production-like)
CLOUDINARY_URL=

# Google Maps (item detail map)
GOOGLE_MAPS_API_KEY=
```

### 3. Create and reset database

```bash
bin/rails db:reset
```

This project seeds CUHK colleges and hostels from centralized constants.

### 4. Run app and worker

```bash
bin/rails server
bundle exec sidekiq -C config/sidekiq.yml
```

Open: `http://localhost:3000`

## Docker Development / CI-style Run

```bash
docker compose up -d
docker compose run --rm -e RAILS_ENV=test web bin/rails db:create
docker compose run --rm -e RAILS_ENV=test web bin/rails db:schema:load
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec
docker compose run --rm -e RAILS_ENV=test web bundle exec cucumber
```

## Testing

### RSpec

```bash
bundle exec rspec
```

### Cucumber

```bash
bundle exec cucumber
```

### Coverage (SimpleCov)

After running RSpec, open:

- `coverage/index.html`

For submission, include a screenshot from this report in your deliverable package.

## Deployment Notes

- Containerized deployment is configured via Dockerfile and heroku.yml
- Heroku add-ons expected:
	- Heroku Postgres
	- Heroku Redis
- Production uses:
	- Redis for ActionCable/Sidekiq/cache
	- Cloudinary for ActiveStorage
	- SendGrid SMTP when SENDGRID_API_KEY is present
	- Google Maps uses GOOGLE_MAPS_API_KEY (or credentials fallback)

## Routes Overview

- root -> marketplace home (home#index)
- GET /autocomplete -> live search results
- resources :items
- resources :chat_rooms with:
	- GET /chat_rooms/unread_snapshot
	- PATCH /chat_rooms/:id/mark_read
	- PATCH /chat_rooms/:id/reserve_item
	- PATCH /chat_rooms/:id/release_item
	- PATCH /chat_rooms/:id/mark_sold
	- nested resources :messages, only: :create

## Feature Ownership

| Feature | Primary Developer | Secondary Developers | Notes |
| --- | --- | --- | --- |
| Auth, user profile, tenant model (College/Hostel) | Kixenon | mandunee, daniellee375 | Devise + association/validation hardening |
| Item management and listing lifecycle | mandunee | Kixenon, daniellee375 | CRUD, owner authorization, status controls |
| Search + typo suggestion + autocomplete | mandunee | Kixenon, brianlhhui-cmyk | PgSearch + DidYouMean + Turbo dropdown |
| Real-time chat, typing, online status, unread sync | Kixenon | daniellee375, mandunee | ActionCable channels + Turbo unread UX |
| Map/location logistics integration | brianlhhui-cmyk | Kixenon, daniellee375 | Item map, route fallback/retry fixes |
| Background jobs and digest email | daniellee375 | mandunee, Kixenon | Sidekiq cron + ActionMailer SendGrid config |
| CI and test infrastructure | Kixenon | daniellee375, mandunee | RSpec/Cucumber/SimpleCov + Docker-based CI |
