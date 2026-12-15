import 'dart:math';

import 'package:dio/dio.dart';

// Open Trivia DB allows one request every 5 seconds per IP.
// This interceptor keeps requests at least [minGap] apart, and tries again
// (waiting 1 s, 2 s, 4 s) when the server is slow or broken.
// Because of the gap, the first game can take ~5 s to start: the token
// request and the question request must be 5 s apart.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    this.minGap = const Duration(seconds: 5),
    this.maxRetries = 3,
    this.baseDelay = const Duration(seconds: 1),
  });

  final Dio _dio;
  final Duration minGap;
  final int maxRetries;
  final Duration baseDelay;

  DateTime? _lastRequestAt;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final now = DateTime.now();
    var sendAt = now;
    if (_lastRequestAt != null && _lastRequestAt!.add(minGap).isAfter(now)) {
      sendAt = _lastRequestAt!.add(minGap);
    }
    // Saved before waiting, so a request that comes meanwhile queues after it.
    _lastRequestAt = sendAt;

    await Future.delayed(sendAt.difference(now));
    handler.next(options);
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final data = response.data;
    final rateLimited = data is Map && data['response_code'] == 5;
    if (!rateLimited) {
      handler.next(response);
      return;
    }

    try {
      final retried = await _tryAgain(response.requestOptions);
      if (retried == null) {
        handler.next(response);
        return;
      }
      handler.resolve(retried);
    } on DioException catch (e) {
      handler.reject(e);
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (!_shouldRetry(err)) {
      handler.next(err);
      return;
    }

    try {
      final retried = await _tryAgain(err.requestOptions);
      if (retried == null) {
        handler.next(err);
        return;
      }
      handler.resolve(retried);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  // Timeouts and server errors may fix themselves. No internet
  // (connectionError) is never retried: the app should switch to
  // saved questions at once.
  bool _shouldRetry(DioException err) {
    final type = err.type;
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout) {
      return true;
    }
    final status = err.response?.statusCode;
    return status != null && (status >= 500 || status == 429);
  }

  // Returns null when there are no tries left.
  Future<Response?> _tryAgain(RequestOptions options) async {
    final attempt = options.extra['retryCount'] as int? ?? 0;
    if (attempt >= maxRetries) return null;

    await Future.delayed(baseDelay * pow(2, attempt));
    options.extra['retryCount'] = attempt + 1;
    return _dio.fetch(options);
  }
}
