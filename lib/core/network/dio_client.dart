import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'interceptors/error_mapping_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'interceptors/token_interceptor.dart';

Dio createDio(AppConfig config) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: config.connectTimeout,
      receiveTimeout: config.receiveTimeout,
      headers: config.headers,
      responseType: ResponseType.json,
    ),
  );

  // Order matters. Retry is first so its 5 s wait happens before anything
  // else and it sees raw timeouts and response_code 5. Token is second so it
  // can repair response_code 3/4 before they are turned into errors. Error
  // mapping is third, when only real errors are left. Logging is last so it
  // logs what is really sent, and it is only added in dev.
  dio.interceptors.addAll([
    RetryInterceptor(dio, minGap: config.requestGap),
    TokenInterceptor(dio),
    ErrorMappingInterceptor(),
    if (config.enableLogging) LoggingInterceptor(),
  ]);
  return dio;
}