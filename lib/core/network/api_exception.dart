import 'package:dio/dio.dart';

enum ApiErrorType {
  noInternet,
  timeout,
  server,
  rateLimited,
  noResults,
  invalidParameter,
  tokenError,
  unknown,
}

class ApiException implements Exception {
  const ApiException(this.type, this.message);

  factory ApiException.of(ApiErrorType type) =>
      ApiException(type, _messageFor(type));

  final ApiErrorType type;
  final String message;

  bool get isOffline =>
      type == ApiErrorType.noInternet || type == ApiErrorType.timeout;

  static ApiException from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final inner = error.error;
      if (inner is ApiException) return inner;
      return ApiException.of(_typeOf(error));
    }
    return ApiException.of(ApiErrorType.unknown);
  }

  static ApiErrorType _typeOf(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ApiErrorType.timeout,
      DioExceptionType.connectionError => ApiErrorType.noInternet,
      DioExceptionType.badResponse => _typeOfStatus(error.response?.statusCode),
      _ => ApiErrorType.unknown,
    };
  }

  static ApiErrorType _typeOfStatus(int? status) {
    if (status == 429) return ApiErrorType.rateLimited;
    if (status != null && status >= 500) return ApiErrorType.server;
    return ApiErrorType.unknown;
  }

  static String _messageFor(ApiErrorType type) => switch (type) {
    ApiErrorType.noInternet => 'No internet connection.',
    ApiErrorType.timeout => 'The server is taking too long. Please try again.',
    ApiErrorType.server =>
    'The trivia server has a problem. Please try again later.',
    ApiErrorType.rateLimited =>
    'Too many requests. Wait a few seconds and try again.',
    ApiErrorType.noResults =>
    'Not enough questions for this category and difficulty. '
        'Try fewer questions or another category.',
    ApiErrorType.invalidParameter => 'Something is wrong with this request.',
    ApiErrorType.tokenError =>
    "Couldn't get fresh questions. Please try again.",
    ApiErrorType.unknown => 'Something went wrong. Please try again.',
  };

  @override
  String toString() => message;
}