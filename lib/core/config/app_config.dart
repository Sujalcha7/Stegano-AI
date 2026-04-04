class AppConfig {
  AppConfig._();

  // Override with --dart-define=BACKEND_BASE_URL=http://host:port
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'https://stegano-ai-backend.onrender.com',
  );

  static String get apiV1BaseUrl => '$backendBaseUrl/api/v1';
}
