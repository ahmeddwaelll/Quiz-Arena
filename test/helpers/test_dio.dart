import 'package:dio/dio.dart';
import 'package:quiz_arena/core/config/app_config.dart';
import 'package:quiz_arena/core/network/dio_client.dart';
import 'package:quiz_arena/core/network/interceptors/retry_interceptor.dart';

import 'fake_http_adapter.dart';

/// The app's real Dio (same interceptors, same order) talking to [adapter]
/// instead of the internet, with no waiting between requests or retries.
///
/// ```dart
/// final adapter = FakeHttpAdapter()..reply({'response_code': 0, 'results': []});
/// final dio = createTestDio(adapter);
/// ```
/// `withInterceptors: false` gives a plain Dio, to test one interceptor alone.
Dio createTestDio(FakeHttpAdapter adapter, {bool withInterceptors = true}) {
  final dio = createDio(
    const AppConfig(
      environment: AppEnvironment.dev,
      baseUrl: 'https://opentdb.com',
      connectTimeout: Duration(seconds: 1),
      receiveTimeout: Duration(seconds: 1),
      enableLogging: false,
      requestGap: Duration.zero,
      headers: {'Accept': 'application/json'},
    ),
  )..httpClientAdapter = adapter;

  if (!withInterceptors) {
    dio.interceptors.clear();
    return dio;
  }
  // Same place in the order, but retries after 1 ms instead of 1 s.
  final i = dio.interceptors.indexWhere((x) => x is RetryInterceptor);
  dio.interceptors[i] = RetryInterceptor(
    dio,
    minGap: Duration.zero,
    baseDelay: const Duration(milliseconds: 1),
  );
  return dio;
}
