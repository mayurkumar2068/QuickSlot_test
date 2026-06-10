# QuickSlot Flutter App

## Architecture

```text
app/lib/src/
  core/
    config.dart
    constants/app_strings.dart
    constants/storage_keys.dart
    utils/app_dialogs.dart
    theme/app_colors.dart
    theme.dart
  data/
    models.dart
    quickslot_api.dart
  state/
    providers.dart
  ui/
    screens/
    widgets/
```

## Environment profiles

Reference configs:
- `config/env/development.json`
- `config/env/production.json`

Runtime uses `--dart-define`.

## Run (Android emulator)

```bash
flutter pub get
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000 \
  --dart-define=ENABLE_VERBOSE_LOGS=true
```

## Run (physical device)

```bash
adb reverse tcp:8000 tcp:8000
flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

## Login and register

- Register directly from app (name + username + email + password)
- Or use demo credentials:
  - `aarav / aarav@123`
  - `diya / diya@123`
  - `rohan / rohan@123`

## CI checks

- `flutter analyze`
- `flutter test`
