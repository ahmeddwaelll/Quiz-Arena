enum AppEnvironment { dev, prod }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.baseUrl,
    required this.connectTimeout,
    required this.receiveTimeout,
    required this.enableLogging,
    required this.requestGap,
    required this.headers,
  });

  final AppEnvironment environment;
  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableLogging;
  final Duration requestGap;
  final Map<String, String> headers;

  static const dev = AppConfig(
    environment: AppEnvironment.dev,
    baseUrl: 'https://opentdb.com',
    connectTimeout: Duration(seconds: 10),
    receiveTimeout: Duration(seconds: 15),
    enableLogging: true,
    requestGap: Duration(seconds: 5),
    headers: {'Accept': 'application/json'},
  );

  static const prod = AppConfig(
    environment: AppEnvironment.prod,
    baseUrl: 'https://opentdb.com',
    connectTimeout: Duration(seconds: 8),
    receiveTimeout: Duration(seconds: 10),
    enableLogging: false,
    requestGap: Duration(seconds: 5),
    headers: {'Accept': 'application/json'},
  );

  static AppConfig forName(String name) => name == 'prod' ? prod : dev;

  static AppConfig fromEnvironment() =>
      forName(const String.fromEnvironment('ENV', defaultValue: 'dev'));
}