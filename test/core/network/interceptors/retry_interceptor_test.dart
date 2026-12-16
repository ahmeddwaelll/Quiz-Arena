import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/network/api_exception.dart';
import 'package:quiz_arena/core/network/interceptors/error_mapping_interceptor.dart';
import 'package:quiz_arena/core/network/interceptors/retry_interceptor.dart';

import '../../../helpers/fake_http_adapter.dart';

const ok = {'response_code': 0, 'results': []};

void main() {
  late FakeHttpAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = FakeHttpAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://opentdb.com'))
      ..httpClientAdapter = adapter;
    dio.interceptors.addAll([
      RetryInterceptor(
        dio,
        minGap: Duration.zero,
        baseDelay: const Duration(milliseconds: 10),
      ),
      ErrorMappingInterceptor(),
    ]);
  });

  test('RTY-02 timeout, then success: one retry', () async {
    adapter
      ..fail(DioExceptionType.connectionTimeout)
      ..reply(ok);

    final response = await dio.get('/api.php');

    expect(response.data['response_code'], 0);
    expect(adapter.requests.length, 2);
  });

  test('RTY-03 timeout every time: 1 + 3 tries, then timeout', () async {
    for (var i = 0; i < 4; i++) {
      adapter.fail(DioExceptionType.connectionTimeout);
    }

    try {
      await dio.get('/api.php');
      fail('The request should have failed');
    } catch (e) {
      expect(ApiException.from(e).type, ApiErrorType.timeout);
    }
    expect(adapter.requests.length, 4);
  });
}
