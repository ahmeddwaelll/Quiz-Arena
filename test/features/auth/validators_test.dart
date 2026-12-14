import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/auth/validators.dart';

void main() {
  test('VAL-01 nickname must be 3 to 15 characters', () {
    expect(Validators.validateNickname('ab'), isNotNull);
    expect(Validators.validateNickname('abc'), isNull);
    expect(Validators.validateNickname('a' * 15), isNull);
    expect(Validators.validateNickname('a' * 16), isNotNull);
    expect(Validators.validateNickname(''), 'Nickname is required');
  });

  test('VAL-02 email, password and confirm errors', () {
    expect(Validators.validateEmail('sara.test.com'), 'Enter a valid email');
    expect(Validators.validatePassword('12345'), 'At least 6 characters');
    expect(
      Validators.validateConfirmPassword('123456', '654321'),
      "Passwords don't match",
    );
  });
}
