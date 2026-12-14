import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_http_adapter.dart';

void main() {
  test(
    'HLP-01 returns queued responses in order and records requests',
    () async {
      final adapter = FakeHttpAdapter()
        ..reply({'n': 1})
        ..reply({'n': 2}, status: 201);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;

      final first = await dio.get('/api.php', queryParameters: {'amount': 10});
      final second = await dio.get('/api_category.php');

      expect(first.data, {'n': 1});
      expect(second.data, {'n': 2});
      expect(second.statusCode, 201);
      expect(adapter.requests.map((r) => r.path), [
        '/api.php',
        '/api_category.php',
      ]);
      expect(adapter.requests.first.queryParameters, {'amount': 10});
    },
  );

  test('HLP-01 fail() throws the chosen DioException type', () async {
    final adapter = FakeHttpAdapter()..fail(DioExceptionType.connectionError);
    final dio = Dio()..httpClientAdapter = adapter;

    await expectLater(
      dio.get('https://example.test/'),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );
  });

  test('HLP-01 handler answers once the queue is empty', () async {
    final adapter = FakeHttpAdapter(
      (options) => FakeHttpAdapter.json({'path': options.path}),
    );
    final dio = Dio()..httpClientAdapter = adapter;

    final response = await dio.get('https://example.test/x');
    expect(response.data, {'path': 'https://example.test/x'});
  });
}
