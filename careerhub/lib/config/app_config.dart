/// Central place for build-time environment configuration.
///
/// Values are supplied at build/run time via `--dart-define-from-file`,
/// e.g. `flutter run --dart-define-from-file=config.dev.json`.
/// Each `const` below falls back to a sensible dev default if the
/// corresponding define is not provided.
class AppConfig {
  /// Base URL for the CareerHub API.
  /// Defaults to the local dev API server used when running as a
  /// Windows desktop app (localhost:5038).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5038',
  );

  /// Current environment name: 'dev' or 'prod'.
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );

  /// Whether crash reporting should be enabled.
  static const bool enableCrashReporting = bool.fromEnvironment(
    'ENABLE_CRASH_REPORTING',
    defaultValue: false,
  );

  /// True when running against the production environment.
  static bool get isProduction => environment == 'prod';
}