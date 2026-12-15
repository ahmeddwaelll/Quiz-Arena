import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint(
      '→ ${options.method} ${options.path} ${options.queryParameters}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;
    var details = '';
    if (data is Map) {
      if (data['response_code'] != null) {
        details += ' response_code=${data['response_code']}';
      }
      if (data['results'] is List) {
        details += ' (${(data['results'] as List).length} results)';
      }
    }
    debugPrint(
      '← ${response.statusCode} ${response.requestOptions.path}$details',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('✗ ${err.requestOptions.path} ${err.type.name}');
    handler.next(err);
  }
}