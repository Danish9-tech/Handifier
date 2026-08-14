class AppConfig {
  const AppConfig._();

  /// Set with `--dart-define=API_BASE_URL=https://api.example.com`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Set to false when the app must operate without a remote AI service.
  static const bool enableRemoteChat = bool.fromEnvironment(
    'ENABLE_REMOTE_CHAT',
    defaultValue: true,
  );

  /// Enables development-only diagnostics without exposing secrets.
  static const bool enableDebugLogging = bool.fromEnvironment(
    'ENABLE_DEBUG_LOGGING',
    defaultValue: false,
  );

  static bool get hasApiBaseUrl => apiBaseUrl.trim().isNotEmpty;

  static Uri endpoint(String path) {
    if (!hasApiBaseUrl) {
      throw const AppConfigurationException(
        'The API base URL is not configured. Set API_BASE_URL at build time.',
      );
    }

    final normalizedBase = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }
}

class AppConfigurationException implements Exception {
  final String message;

  const AppConfigurationException(this.message);

  @override
  String toString() => message;
}
