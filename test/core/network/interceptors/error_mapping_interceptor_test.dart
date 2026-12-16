import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/network/api_exception.dart';
import 'package:quiz_arena/core/network/interceptors/error_mapping_interceptor.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_dio.dart';

Dio dioWith(FakeHttpAdapter adapter) =>
    createTestDio(adapter, withInterceptors: false)
      ..interceptors.add(ErrorMappingInterceptor());

Future<ApiException> errorOf(Dio dio) async {
  try {
    await dio.get('/api.php');
  } on DioException catch (e) {
    return ApiException.from(e);
  }
  fail('Expected the request to fail');
}

void main() {
  test('ERR-01 response_code 1 becomes noResults', () async {
    final adapter = FakeHttpAdapter()
      ..reply({'response_code': 1, 'results': []});

    final error = await errorOf(dioWith(adapter));

    expect(error.type, ApiErrorType.noResults);
    expect(error.message, ApiException.of(ApiErrorType.noResults).message);
  });

  test('ERR-02 response_code 2 becomes invalidParameter', () async {
    final adapter = FakeHttpAdapter()
      ..reply({'response_code': 2, 'results': []});

    final error = await errorOf(dioWith(adapter));

    expect(error.type, ApiErrorType.invalidParameter);
  });

  test('ERR-03 response_code 5 reaching the mapper becomes rateLimited', () async {
    final adapter = FakeHttpAdapter()
      ..reply({'response_code': 5, 'results': []});

    final error = await errorOf(dioWith(adapter));

    expect(error.type, ApiErrorType.rateLimited);
  });

  test('ERR-04 a receive timeout becomes timeout', () async {
    final adapter = FakeHttpAdapter()..fail(DioExceptionType.receiveTimeout);

    final error = await errorOf(dioWith(adapter));

    expect(error.type, ApiErrorType.timeout);
  });

  test('ERR-05 a connection error becomes noInternet and is offline', () async {
    final adapter = FakeHttpAdapter()..fail(DioExceptionType.connectionError);

    final error = await errorOf(dioWith(adapter));

    expect(error.type, ApiErrorType.noInternet);
    expect(error.isOffline, isTrue);
  });

  test('ERR-06 HTTP 500 becomes server', () async {
    final adapter = FakeHttpAdapter()..reply({'error': 'boom'}, status: 500);

    final error = await errorOf(dioWith(adapter));

    expect(error.type, ApiErrorType.server);
    expect(error.isOffline, isFalse);
  });

  test('ERR-07 response_code 0 passes through unchanged', () async {
    final adapter = FakeHttpAdapter()
      ..reply({
        'response_code': 0,
        'results': [
          {'question': 'Q'},
        ],
      });

    final response = await dioWith(adapter).get('/api.php');

    expect(response.statusCode, 200);
    expect(response.data['response_code'], 0);
    expect(response.data['results'], hasLength(1));
  });
}