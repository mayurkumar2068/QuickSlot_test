# QuickSlot

**Version:** `1.0.0` · **Build:** `1` · **Release:** v1.0.0 (Initial Production Release)

QuickSlot is a production-ready sports slot booking platform. Users discover venues, pick a date and time slot, confirm a booking, and manage reservations — with a backend that prevents double booking under concurrent load.

| Layer | Stack |
|-------|-------|
| Mobile | Flutter 3 · Riverpod · Dio · SharedPreferences |
| Backend | FastAPI · SQLAlchemy · JWT · Pydantic |
| Database | MySQL (production) · SQLite (local fallback) |
| Deploy | Railway (backend) · GitHub Actions (CI/CD) |

**Production API:** `https://quickslottest-production.up.railway.app`

---

## Release Notes — v1.0.0 (Build 1)

### What's included

- **Onboarding** — 3-slide first-run experience with branded illustrations
- **Authentication** — Register, Login, Continue as Guest; JWT bearer sessions
- **Venues** — Browse seeded sports venues with green gradient shell UI
- **Slot booking** — Date picker, availability grid, review sheet, success flow
- **My Bookings** — Upcoming, Completed, and Cancelled tabs with cancel support
- **Profile** — User account details, app version, build number, environment, API URL, logout
- **Modern navigation** — Floating 3-tab bottom bar (Venues · Bookings · Profile)
- **Concurrency-safe booking** — DB unique constraint; `409 Conflict` on race conditions
- **CI/CD** — Frontend analyze/test, backend compile/test, Railway deploy on `main`

### Known limitations (v1.0.0)

- No refresh tokens or token revocation store
- Cancelled bookings cached locally on device (SharedPreferences) for UX
- No live slot polling / WebSocket updates
- Schema managed via `create_all` (Alembic migrations not yet added)

---

## Purpose

Sports venues still rely on phone calls and manual slot tracking. That leads to:

- Poor user experience (no real-time availability)
- Double bookings when two users pick the same slot
- No single place to view or cancel reservations

QuickSlot solves this with a **mobile-first booking flow** backed by a **REST API** that enforces slot uniqueness at the database level.

---

## User Flow

```text
Splash → Onboarding (first run) → Auth (Login / Register / Guest)
  → Home (3 tabs)
       ├── Venues      → Venue detail → Pick date → Pick slot → Review → Confirm
       ├── Bookings    → Upcoming | Completed | Cancelled
       └── Profile     → Account info · App version · Logout
```

### Demo credentials

| Username | Password |
|----------|----------|
| `aarav` | `aarav@123` |
| `diya` | `diya@123` |
| `rohan` | `rohan@123` |

You can also **Register** a new account or tap **Continue as Guest** (uses `aarav` credentials).

**Reset demo flow:** Logout from Profile — onboarding resets so you can show the full journey again.

### Seeded venues

Defined in `server/app/seed.py`:

- Neon Arena Badminton
- SkyKick Turf
- Quantum Court

---

## Functionality

### Mobile app (`app/`)

| Feature | Description |
|---------|-------------|
| Splash | Branded launch screen (~2.2s) |
| Onboarding | 3 slides; persisted via `onboarding_seen` in SharedPreferences |
| Auth | Login, register, guest; session restored from stored JWT |
| Venues | List venues; tap to open slot booking |
| Slot grid | Available / booked / selected states; horizontal date chips |
| Booking review | Bottom sheet with venue, date, time, price before confirm |
| My Bookings | Filter by upcoming, past, cancelled; pull-to-refresh |
| Cancel booking | API delete + local cancelled list for Cancelled tab |
| Profile | Name, username, email, version `v1.0.0 (1)`, env, API URL |
| Error handling | Dialogs for API errors; empty/loading/error UI states |

### Backend API (`server/`)

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| `GET` | `/health` | No | Health check |
| `POST` | `/auth/register` | No | Create account + JWT |
| `POST` | `/auth/login` | No | Login + JWT |
| `GET` | `/auth/me` | Bearer | Current user |
| `POST` | `/auth/logout` | Bearer | Logout acknowledgement |
| `GET` | `/venues` | Bearer | List venues |
| `GET` | `/venues/{id}/slots?date=YYYY-MM-DD` | Bearer | Slots + availability |
| `POST` | `/bookings` | Bearer | Create booking |
| `GET` | `/users/{id}/bookings` | Bearer | User bookings |
| `DELETE` | `/bookings/{id}` | Bearer | Cancel booking |

### Core booking guarantee

A slot cannot be double-booked. Enforced by DB unique constraint on `(venue_id, slot_id, booking_date)`.

Concurrent requests on the same slot:

- One returns `201 Created`
- One returns `409 Conflict`

---

## Architecture & Design Patterns

### Monorepo layout

```text
QuickSlot_test/
├── app/                          # Flutter mobile client
│   ├── lib/src/
│   │   ├── core/                 # Config, constants, theme, utils
│   │   ├── domain/               # Entities, repositories (interfaces), validators
│   │   ├── data/                 # API client + repository implementations
│   │   ├── state/                # Riverpod providers, controllers, DI
│   │   └── ui/
│   │       ├── screens/          # Feature screens
│   │       └── widgets/          # Reusable UI components
│   ├── config/env/               # Environment reference JSON
│   ├── assets/branding/          # Onboarding & booking images
│   └── test/                     # Widget tests
├── server/                       # FastAPI backend
│   ├── app/
│   │   ├── api/                  # Routes + FastAPI dependencies
│   │   ├── services/             # Business logic layer
│   │   ├── models.py             # SQLAlchemy ORM entities
│   │   ├── schemas.py            # Pydantic request/response DTOs
│   │   ├── database.py           # DB session factory
│   │   └── seed.py               # Startup seed data
│   ├── tests/
│   └── Dockerfile
├── .github/workflows/            # CI/CD pipelines
└── railway.toml                  # Railway deploy config
```

### Flutter — Clean Architecture

```text
Presentation   UI (screens/widgets) — layout, navigation, dialogs only
      ↓
Application    state/ — Riverpod controllers & providers
      ↓
Domain         domain/ — entities, repository interfaces, validators, services
      ↓
Data           data/ — QuickSlotApi + repository implementations
      ↓
Core           core/ — config, theme, constants
```

| Pattern | Where | Purpose |
|---------|-------|---------|
| **Clean Architecture** | `ui` → `state` → `domain` → `data` | UI never calls API directly |
| **Repository pattern** | `domain/repositories/` + `data/repositories/` | Abstract data access behind interfaces |
| **Application controllers** | `AuthController`, `BookingController` | Orchestrate use cases & state |
| **Domain validators** | `AuthValidator` | Login/register rules outside UI |
| **Domain services** | `BookingFilterService`, `BookingErrorMapper` | Pure business rules |
| **Entities** | `domain/entities/models.dart` | App-wide domain models |
| **Dependency injection** | Riverpod providers in `state/` | Swappable repos in tests |
| **Feature screens** | `ui/screens/*.dart` | Presentation only |

### Backend — service-oriented API

```text
API Routes (FastAPI router)
    ↓ Depends()
Services (auth_service, booking_service)
    ↓
SQLAlchemy ORM (models) + Pydantic schemas
```

| Pattern | Where | Purpose |
|---------|-------|---------|
| **Router + service layer** | `api/routes.py` → `services/` | Thin controllers, fat services |
| **Dependency injection** | `api/dependencies.py` | JWT auth, DB session per request |
| **DTO / schema validation** | `schemas.py` (Pydantic) | Request/response contracts |
| **ORM repository** | SQLAlchemy `Session` | Persistence abstraction |
| **Integrity constraint** | `Booking` unique index | Race-condition safety |

### UI design system

- **Colors:** Green primary (`#179C46`), white cards, muted text (`app_colors.dart`)
- **Typography:** Google Fonts Inter (`theme.dart`)
- **Shell:** `GreenShellHeader` + `GreenShellBody` overlapping card pattern
- **Navigation:** Floating rounded `AppBottomNav` with 3 tabs
- **Material 3** components with custom button/input themes

---

## Build Version

| Field | Value | Source |
|-------|-------|--------|
| App name | Quick Slot | `app_strings.dart` |
| Version name | `1.0.0` | `pubspec.yaml` + `app_meta.dart` |
| Build number | `1` | `pubspec.yaml` (`version: 1.0.0+1`) |
| Display label | `v1.0.0 (1)` | Profile screen · `AppMeta.versionLabel` |
| Dart SDK | `^3.8.1` | `pubspec.yaml` |
| Python | `3.12` | Backend CI |

### Bump version for a new release

1. Update `app/pubspec.yaml`:
   ```yaml
   version: 1.0.1+2   # name+build
   ```
2. Update `app/lib/src/core/constants/app_meta.dart`:
   ```dart
   static const String version = '1.0.1';
   static const String buildNumber = '2';
   ```
3. Add a new section under **Release Notes** in this README.

### Build release APK

```bash
cd app
flutter pub get
flutter build apk --release \
  --build-name=1.0.0 \
  --build-number=1 \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://quickslottest-production.up.railway.app
```

Output: `app/build/app/outputs/flutter-apk/app-release.apk`

---

## How to Run

### Prerequisites

- Flutter SDK (stable channel)
- Python 3.12+
- Android Studio / Xcode (for emulators) or a physical device
- Optional: MySQL for non-SQLite local backend

### Backend (local)

```bash
cd server
cp .env.development.example .env
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

**MySQL (optional):** set in `server/.env`:

```env
DATABASE_URL=mysql+pymysql://<user>:<password>@localhost:3306/quickslot
```

API docs: `http://127.0.0.1:8000/docs`

### Flutter app (emulator)

```bash
cd app
flutter pub get
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000 \
  --dart-define=ENABLE_VERBOSE_LOGS=true
```

### Flutter app (physical Android device)

```bash
adb reverse tcp:8000 tcp:8000
cd app
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

### Flutter app (production API)

```bash
cd app
flutter run \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://quickslottest-production.up.railway.app
```

### Environment variables (Flutter)

| Define | Default | Description |
|--------|---------|-------------|
| `APP_ENV` | `development` | `development` · `staging` · `production` |
| `API_BASE_URL` | Railway production URL | Backend base URL |
| `ENABLE_VERBOSE_LOGS` | `false` | Verbose HTTP logging |

Reference configs: `app/config/env/development.json`, `app/config/env/production.json`

### Verify locally

```bash
# Frontend
cd app && flutter analyze && flutter test

# Backend
cd server && python -m compileall app && pytest
```

---

## CI/CD

### Pipelines

| Workflow | File | Trigger | Actions |
|----------|------|---------|---------|
| **Frontend CI** | `.github/workflows/frontend-ci.yml` | PR/push to `main` (`app/**`) | `flutter pub get` → `analyze` → `test` |
| **Backend CI** | `.github/workflows/backend-ci.yml` | PR/push to `main` (`server/**`) | `pip install` → `compileall` → `pytest` |
| **Deploy Backend** | `.github/workflows/deploy-backend-railway.yml` | Push to `main` (`server/**`) or manual | `railway up --ci` |

### Railway deployment

- Config: `railway.toml` (Dockerfile at `server/Dockerfile`)
- Health check: `GET /health`
- Required GitHub secrets:
  - `RAILWAY_TOKEN`
  - `RAILWAY_SERVICE`

### Environment files (do not commit secrets)

| File | Use |
|------|-----|
| `server/.env.development.example` | Local dev template |
| `server/.env.production.example` | Production template |
| `server/.env` | Local only (gitignored) |

---

## Testing

| Suite | Location | Coverage |
|-------|----------|----------|
| Flutter widget test | `app/test/widget_test.dart` | Splash → auth welcome flow |
| Backend unit tests | `server/tests/test_booking_service.py` | Booking service logic |

---

## Roadmap (post v1.0.0)

1. Alembic migrations instead of `create_all` only
2. Refresh tokens + server-side revocation
3. Integration tests for concurrent booking races
4. WebSocket / polling for live slot updates
5. Offline cache for My Bookings
6. Flutter build flavors (dev / staging / prod) with separate app IDs
7. Observability: structured logging, metrics, Sentry

---

## License & Submission

Built for the QuickSlot hackathon assignment. Demo users and venue data are seeded automatically on backend startup.
