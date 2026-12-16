import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/config/app_config.dart';

void main() {
  test('CFG-01 dev config uses opentdb with logging and a 5 s gap', () {
    final config = AppConfig.forName('dev');
    expect(config.environment, AppEnvironment.dev);
    expect(config.baseUrl, 'https://opentdb.com');
    expect(config.enableLogging, isTrue);
    expect(config.requestGap, const Duration(seconds: 5));
  });

  test('CFG-02 prod turns logging off and unknown names fall back to dev', () {
    expect(AppConfig.forName('prod').environment, AppEnvironment.prod);
    expect(AppConfig.forName('prod').enableLogging, isFalse);
    expect(AppConfig.forName('anything').environment, AppEnvironment.dev);
  });
}