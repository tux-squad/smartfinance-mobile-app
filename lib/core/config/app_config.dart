/// Global application configuration loaded from compile-time environment.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.requestTimeout = const Duration(seconds: 35),
  });

  /// Base URL of the SmartFinance Drive REST API.
  final String apiBaseUrl;

  /// Default HTTP request timeout.
  final Duration requestTimeout;

  /// Creates configuration from `--dart-define` values with production defaults.
  factory AppConfig.fromEnvironment() {
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://smartfinance-drive-platform.onrender.com',
    );
    return const AppConfig(apiBaseUrl: baseUrl);
  }
}
