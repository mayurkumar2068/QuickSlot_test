enum AppFlavor { development, staging, production }

class AppEnvironment {
  static const String productionApiBaseUrl =
      'https://quickslottest-production.up.railway.app';

  static const String appEnvName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: productionApiBaseUrl,
  );

  static const bool enableVerboseLogs = bool.fromEnvironment(
    'ENABLE_VERBOSE_LOGS',
    defaultValue: false,
  );

  static AppFlavor get flavor {
    switch (appEnvName) {
      case 'production':
        return AppFlavor.production;
      case 'staging':
        return AppFlavor.staging;
      case 'development':
      default:
        return AppFlavor.development;
    }
  }

  static bool get isProduction => flavor == AppFlavor.production;
}

// Kept for backwards compatibility with earlier imports.
class AppConfig {
  static const String apiBaseUrl = AppEnvironment.apiBaseUrl;
}
