# QuickSlot API

Production-ready FastAPI backend for QuickSlot booking flow.

## Stack

- FastAPI
- SQLAlchemy ORM
- MySQL (production) / SQLite (development fallback)
- Docker (Railway deploy)

## Folder structure

```text
server/
  app/
    api/              # Route and dependency layer
    services/         # Business/domain services
    config.py         # Typed environment settings
    database.py       # DB engine/session config
    models.py         # SQLAlchemy models
    schemas.py        # Request/response schemas
    seed.py           # Seed users/venues/slots
    main.py           # App bootstrap
  tests/
  .env.example
  .env.development.example
  .env.production.example
  Dockerfile
  requirements.txt
```

## Environment setup

```bash
cp .env.development.example .env
```

For MySQL, update `DATABASE_URL`:

```env
DATABASE_URL=mysql+pymysql://<mysql-user>:<mysql-password>@localhost:3306/quickslot
```

## Local run

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

The app auto-creates tables and seeds:
- 3 users
- 3 venues
- hourly slots from 6 AM to 10 PM

Demo credentials:
- `aarav / aarav@123`
- `diya / diya@123`
- `rohan / rohan@123`

## Auth endpoints

- `POST /auth/register`
- `POST /auth/login`
- `GET /auth/me`

Bearer token from login/register is required for:
- `GET /venues`
- `GET /venues/{id}/slots?date=YYYY-MM-DD`
- `POST /bookings`
- `GET /users/{id}/bookings`
- `DELETE /bookings/{id}`

## CI checks

- `python -m compileall app`
- `pytest`

## Deployment (Railway)

This repo includes:
- root `railway.toml`
- `server/Dockerfile`
- GitHub workflow `.github/workflows/deploy-backend-railway.yml`

Required GitHub secrets:
- `RAILWAY_TOKEN`
- `RAILWAY_SERVICE` (service name or ID)
