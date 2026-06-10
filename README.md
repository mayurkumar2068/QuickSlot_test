# QuickSlot - Production-Ready Monorepo

QuickSlot is a sports-slot booking system with:
- Flutter mobile client (`app/`)
- FastAPI backend (`server/`)
- MySQL-first persistence (with SQLite local fallback)
- JWT auth (register/login/me + bearer-protected operations)

## Current architecture

```text
QuickSlot_test/
  app/
    lib/src/
      core/                 # config, constants, theme
      data/                 # API client + DTO models
      state/                # Riverpod providers
      ui/screens/           # presentation layer
      ui/widgets/           # reusable UI widgets
    config/env/             # environment reference files
  server/
    app/
      api/                  # routes + request dependencies
      services/             # business logic
      config.py             # typed env config
      database.py           # SQLAlchemy setup
      models.py             # entities
      schemas.py            # API contracts
      seed.py               # startup seed data
    tests/
  .github/workflows/        # CI/CD
  railway.toml              # Railway deployment config
```

## Core booking guarantee

A slot cannot be double-booked.

Enforced by DB unique constraint:
`(venue_id, slot_id, booking_date)`.

Concurrent requests on same slot:
- one returns `201 Created`
- one returns `409 Conflict`

## Demo credentials (How to use)

You can either register a new user from app, or login with demo users:

- `aarav / aarav@123`
- `diya / diya@123`
- `rohan / rohan@123`

All booking operations run with bearer token from login/register response.

## Seed data source

All demo names/data come from backend seed/service files:
- venues + users seed: `server/app/seed.py`
  - `Neon Arena Badminton`
  - `SkyKick Turf`
  - `Quantum Court`
  - users: `Aarav`, `Diya`, `Rohan`
- auth + demo credential seeding: `server/app/seed.py`

## Backend local setup

```bash
cd server
cp .env.development.example .env
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### MySQL configuration

Change `DATABASE_URL` in `server/.env`:

```env
DATABASE_URL=mysql+pymysql://<mysql-user>:<mysql-password>@localhost:3306/quickslot
```

## Flutter local setup

```bash
cd app
flutter pub get
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000 \
  --dart-define=ENABLE_VERBOSE_LOGS=true
```

For physical Android devices (recommended), run once:

```bash
adb reverse tcp:8000 tcp:8000
```

Then keep API URL as `http://127.0.0.1:8000`.

## CI/CD

### Frontend CI
- Workflow: `.github/workflows/frontend-ci.yml`
- Runs `flutter analyze` + `flutter test`

### Backend CI
- Workflow: `.github/workflows/backend-ci.yml`
- Runs `python -m compileall app` + `pytest`

### Backend deploy to Railway
- Workflow: `.github/workflows/deploy-backend-railway.yml`
- Uses Railway CLI with `railway up --service ... --ci`
- Required secrets:
  - `RAILWAY_TOKEN`
  - `RAILWAY_SERVICE`

## Production env guidance

- `server/.env.production.example` provides prod template values
- `server/.env.development.example` provides local defaults
- Keep secrets only in deployment environment (GitHub/Railway), not in repo

## Recommended next improvements

1. Add migrations with Alembic instead of only `create_all`.
2. Add refresh tokens + token revocation strategy.
3. Add integration tests for booking race conditions.
4. Add websocket updates for live slot changes.
5. Add observability: request logging, metrics, and Sentry.
6. Add staged Flutter build flavors (dev/staging/prod) with separate app IDs.
