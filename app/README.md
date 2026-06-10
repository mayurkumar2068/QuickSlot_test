# QuickSlot Flutter App

**Version:** `1.0.0` · **Build:** `1` · See root [README](../README.md) for full release notes.

Mobile client for sports slot booking — Flutter + Riverpod + Dio.

---

## Quick start

```bash
flutter pub get
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Physical Android device:

```bash
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Production API:

```bash
flutter run \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://quickslottest-production.up.railway.app
```

---

## App structure (Clean Architecture)

```text
lib/src/
  app.dart                 # Entry gate: splash → onboarding → auth → home
  core/                    # Config, theme, constants, dialogs
  domain/
    entities/models.dart     # AppUser, Venue, Booking, SlotStatus
    repositories/          # Auth, Booking, Venue interfaces
    validators/            # AuthValidator
    services/              # BookingFilterService, BookingErrorMapper
    exceptions/            # ApiException
    value_objects/         # SlotQuery
  data/
    quickslot_api.dart     # Dio HTTP client
    repositories/          # *RepositoryImpl classes
  state/
    repository_providers.dart
    auth_providers.dart    # AuthController
    booking_controller.dart# confirmBooking, cancelBooking
    booking_providers.dart # FutureProviders + cancelled cache
    app_providers.dart
  ui/                      # Screens & widgets (no direct API calls)
    screens/
      splash_screen.dart
      onboarding_screen.dart
      auth_flow_screen.dart
      home_shell_screen.dart
      venues_screen.dart
      venue_detail_screen.dart
      my_bookings_screen.dart
      profile_screen.dart
    widgets/
      app_logo.dart
      app_bottom_nav.dart
      green_shell_header.dart
      common_widgets.dart
```

---

## Screens & tabs

| Screen | Purpose |
|--------|---------|
| Splash | Launch branding |
| Onboarding | 3 slides (first run only) |
| Auth | Login · Register · Guest |
| Venues | Venue list + green header |
| Venue detail | Date chips · slot grid · book flow |
| My Bookings | Upcoming · Completed · Cancelled |
| Profile | User info · v1.0.0 (1) · logout |

Bottom nav: **Venues** · **Bookings** · **Profile**

---

## Design patterns

- **Clean Architecture:** `ui` → `state` → `domain` → `data`
- **Repository pattern** with interfaces in `domain/`, impls in `data/`
- **BookingController** / **AuthController** — application layer
- **Domain validators & services** — no business logic in widgets
- **Riverpod** for DI and reactive state
- **IndexedStack** in home shell to preserve tab state

---

## Build release APK

```bash
flutter build apk --release \
  --build-name=1.0.0 \
  --build-number=1 \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL=https://quickslottest-production.up.railway.app
```

Update version in both `pubspec.yaml` and `lib/src/core/constants/app_meta.dart`.

---

## Demo login

- `aarav / aarav@123`
- `diya / diya@123`
- `rohan / rohan@123`
- Or **Continue as Guest**

Logout from Profile resets onboarding for demo replay.

---

## CI

```bash
flutter analyze
flutter test
```

Workflow: `.github/workflows/frontend-ci.yml`
