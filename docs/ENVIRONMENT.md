# Environment Matrix

## Flutter (`--dart-define`)

- `APP_ENV`: `development` | `staging` | `production`
- `API_BASE_URL`: backend API URL
- `ENABLE_VERBOSE_LOGS`: `true` | `false`

## Backend (`server/.env`)

- `APP_NAME`: API display name
- `APP_VERSION`: semantic version
- `APP_ENV`: `development` | `production`
- `LOG_LEVEL`: `DEBUG` | `INFO` | `WARNING`
- `HOST`: bind host (`0.0.0.0`)
- `PORT`: bind port (`8000`)
- `DATABASE_URL`: SQLAlchemy URL
- `CORS_ORIGINS`: comma-separated allowed origins
- `JWT_SECRET_KEY`: signing key for access tokens
- `JWT_ALGORITHM`: token algorithm (default `HS256`)
- `JWT_EXP_MINUTES`: access token validity

## Recommended production setup

- Keep `APP_ENV=production`
- Set `DATABASE_URL` to managed MySQL
- Restrict `CORS_ORIGINS` to real frontend domains
- Store all values as platform secrets (Railway/GitHub), not in repository
