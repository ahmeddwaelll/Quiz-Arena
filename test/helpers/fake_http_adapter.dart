import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Stands in for the network in Dio tests: no internet needed.
///
/// ```dart
/// final adapter = FakeHttpAdapter()
///   ..reply({'response_code': 0, 'results': []})
///   ..fail(DioExceptionType.connectionError);
/// final dio = Dio()..httpClientAdapter = adapter;
/// // after the calls:
/// expect(adapter.requests.first.queryParameters['amount'], 10);
/// ```
/// Queued replies are used in order. When the queue is empty, [handler]
/// answers (if given); otherwise the test fails with a clear message.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter([this.handler]);

  /// Answers every request once the queue is empty.
  /// Build its result with [FakeHttpAdapter.json].
  final FutureOr<ResponseBody> Function(RequestOptions options)? handler;

  /// Every request Dio sent, in order (path, query parameters, headers...).
  final List<RequestOptions> requests = [];

  final List<FutureOr<ResponseBody> Function(RequestOptions)> _queue = [];

  /// Queues a JSON response.
  void reply(Object? body, {int status = 200}) =>
      _queue.add((_) => json(body, status: status));

  /// Queues an error, e.g. [DioExceptionType.connectionError] for "offline"
  /// or [DioExceptionType.connectionTimeout].
  void fail(DioExceptionType type) => _queue.add(
    (options) => throw DioException(requestOptions: options, type: type),
  );

  /// A JSON response body.
  static ResponseBody json(Object? body, {int status = 200}) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (_queue.isNotEmpty) return _queue.removeAt(0)(options);
    final handler = this.handler;
    if (handler != null) return handler(options);
    throw StateError('FakeHttpAdapter: no reply queued for ${options.uri}');
  }

  @override
  void close({bool force = false}) {}
}
