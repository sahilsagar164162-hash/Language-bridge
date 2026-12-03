/// Build-time configuration. Nothing secret is stored here.
class AppConfig {
  /// The Gemini key lives on this server, never in the app.
  /// Override at build time:
  ///   flutter build apk --dart-define=AI_BASE_URL=https://your-worker.workers.dev
  static const String aiBaseUrl = String.fromEnvironment(
    'AI_BASE_URL',
    defaultValue: 'http://127.0.0.1:8787',
  );

  /// Optional shared secret that matches AI_APP_SECRET on the backend.
  static const String aiAppSecret = String.fromEnvironment('AI_APP_SECRET');

  static const String appName = 'BhashaBridge';
  static const String appVersion = '0.1.0';
  static const int maxMessageLength = 1200;
}
