import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/network/interceptors/logging_interceptor.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_dio.dart';

void main() {
  test('LOG-01 logging leaves request and response unchanged', () async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) => logs.add(message ?? '');
    addTearDown(() => debugPrint = original);

    final adapter = FakeHttpAdapter()
      ..reply({
        'response_code': 0,
        'results': [
          {'question': 'Q'},
        ],
      });
    final dio = createTestDio(adapter, withInterceptors: false)
      ..interceptors.add(LoggingInterceptor());

    final response = await dio.get('/api.php', queryParameters: {'amount': 10});

    expect(response.statusCode, 200);
    expect(response.data['results'], hasLength(1));
    expect(adapter.requests.single.queryParameters, {'amount': 10});
    expect(logs, hasLength(2));
    expect(logs.first, contains('→ GET /api.php'));
    expect(logs.last, contains('← 200 /api.php'));
  });
}