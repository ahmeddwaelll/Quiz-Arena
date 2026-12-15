import 'package:dio/dio.dart';

// Adds an Open Trivia DB session token to every question request,
// so the API never sends the same question twice in one session.
class TokenInterceptor extends Interceptor {
  TokenInterceptor(this._dio);

  final Dio _dio;
  String? _token;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isQuestionRequest(options)) {
      handler.next(options);
      return;
    }

    try {
      _token ??= await _requestToken();
      options.queryParameters['token'] = _token;
      handler.next(options);
    } on DioException catch (e) {
      handler.reject(e);
    }
  }

  @override
  void onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final options = response.requestOptions;
    final code = _responseCode(response);
    final alreadyRetried = options.extra['tokenRetried'] == true;

    if (!_isQuestionRequest(options) || alreadyRetried) {
      handler.next(response);
      return;
    }

    try {
      if (code == 3) {
        // The API doesn't know our token: get a new one.
        _token = await _requestToken();
      } else if (code == 1 || code == 4) {
        // Not enough unseen questions left for this token: start it fresh.
        await _resetToken();
      } else {
        handler.next(response);
        return;
      }

      // Repeat the request once, marked so it is never repeated again.
      options.extra['tokenRetried'] = true;
      handler.resolve(await _dio.fetch(options));
    } on DioException catch (e) {
      handler.reject(e);
    }
  }

  bool _isQuestionRequest(RequestOptions options) =>
      options.uri.path.endsWith('/api.php');

  int? _responseCode(Response response) {
    final data = response.data;
    if (data is Map) return data['response_code'] as int?;
    return null;
  }

  Future<String> _requestToken() async {
    final response = await _dio.get(
      '/api_token.php',
      queryParameters: {'command': 'request'},
    );
    final data = response.data;
    final token = data is Map ? data['token'] : null;
    if (token is! String) {
      // No token in the reply: fail like any other network error.
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'The API did not send a session token.',
      );
    }
    return token;
  }

  Future<void> _resetToken() async {
    if (_token == null) {
      _token = await _requestToken();
      return;
    }
    await _dio.get(
      '/api_token.php',
      queryParameters: {'command': 'reset', 'token': _token},
    );
  }
}
