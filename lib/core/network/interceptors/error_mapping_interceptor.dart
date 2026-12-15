import 'package:dio/dio.dart';

import '../api_exception.dart';

class ErrorMappingInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;
    final code = data is Map ? data['response_code'] : null;
    final type = code is int ? _typeOfCode(code) : null;
    if (type == null) {
      handler.next(response);
      return;
    }
    handler.reject(
      DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        error: ApiException.of(type),
      ),
      true,
    );
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err.copyWith(error: ApiException.from(err)));
  }

  ApiErrorType? _typeOfCode(int code) => switch (code) {
    1 => ApiErrorType.noResults,
    2 => ApiErrorType.invalidParameter,
    3 || 4 => ApiErrorType.tokenError,
    5 => ApiErrorType.rateLimited,
    _ => null,
  };
}