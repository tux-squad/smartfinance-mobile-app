/// Global application configuration loaded from compile-time environment.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.requestTimeout = const Duration(seconds: 20),
  });

  /// Base URL of the SmartFinance Drive REST API.
  final String apiBaseUrl;

  /// Default HTTP request timeout.
  final Duration requestTimeout;

  /// Creates configuration from `--dart-define` values with local defaults.
  factory AppConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8080',
    );
    return const AppConfig(apiBaseUrl: baseUrl);
  }
}
