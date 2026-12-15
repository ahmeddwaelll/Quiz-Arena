import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/network/interceptors/error_mapping_interceptor.dart';
import 'package:quiz_arena/core/network/interceptors/token_interceptor.dart';

import '../../../helpers/fake_http_adapter.dart';

Map<String, Object?> tokenReply(String token) => {
  'response_code': 0,
  'token': token,
};

Map<String, Object?> questionsReply(int code) => {
  'response_code': code,
  'results': [],
};

void main() {
  late FakeHttpAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = FakeHttpAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://opentdb.com'))
      ..httpClientAdapter = adapter;
    dio.interceptors.addAll([TokenInterceptor(dio), ErrorMappingInterceptor()]);
  });

  // The path and query of request number [i] the fake server got.
  String path(int i) => adapter.requests[i].uri.path;
  Map<String, dynamic> query(int i) => adapter.requests[i].queryParameters;

  test('TOK-01 the first question request gets a token first', () async {
    adapter
      ..reply(tokenReply('abc'))
      ..reply(questionsReply(0));

    await dio.get('/api.php');

    expect(adapter.requests.length, 2);
    expect(path(0), '/api_token.php');
    expect(query(0)['command'], 'request');
    expect(path(1), '/api.php');
    expect(query(1)['token'], 'abc');
  });

  test('TOK-03 code 3: new token, request repeated once', () async {
    adapter
      ..reply(tokenReply('abc'))
      ..reply(questionsReply(3))
      ..reply(tokenReply('def'))
      ..reply(questionsReply(0));

    final response = await dio.get('/api.php');

    expect(response.data['response_code'], 0);
    expect(adapter.requests.length, 4);
    expect(path(2), '/api_token.php');
    expect(query(2)['command'], 'request');
    expect(query(3)['token'], 'def');
  });
}
