import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/config/app_config.dart';
import 'package:quiz_arena/core/network/dio_client.dart';
import 'package:quiz_arena/core/network/interceptors/error_mapping_interceptor.dart';
import 'package:quiz_arena/core/network/interceptors/logging_interceptor.dart';
import 'package:quiz_arena/core/network/interceptors/retry_interceptor.dart';
import 'package:quiz_arena/core/network/interceptors/token_interceptor.dart';

List<Type> ourInterceptors(Dio dio) => [
  for (final interceptor in dio.interceptors)
    if (interceptor is RetryInterceptor ||
        interceptor is TokenInterceptor ||
        interceptor is ErrorMappingInterceptor ||
        interceptor is LoggingInterceptor)
      interceptor.runtimeType,
];

void main() {
  test('NET-01 dev client has the config and 4 interceptors in order', () {
    final dio = createDio(AppConfig.dev);

    expect(dio.options.baseUrl, 'https://opentdb.com');
    expect(dio.options.connectTimeout, const Duration(seconds: 10));
    expect(dio.options.receiveTimeout, const Duration(seconds: 15));
    expect(dio.options.headers['Accept'], 'application/json');
    expect(ourInterceptors(dio), [
      TokenInterceptor,
      RetryInterceptor,
      ErrorMappingInterceptor,
      LoggingInterceptor,
    ]);
  });

  test('NET-02 prod client has 3 interceptors and no logging', () {
    final dio = createDio(AppConfig.prod);

    expect(dio.options.connectTimeout, const Duration(seconds: 8));
    expect(ourInterceptors(dio), [
      TokenInterceptor,
      RetryInterceptor,
      ErrorMappingInterceptor,
    ]);
  });
}