import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/auth/models/auth_exception.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/auth/viewmodels/auth_view_model.dart';

/// Sign-in always fails with "Wrong email or password."
class _WrongPasswordAuth extends Fake implements AuthRepository {
  @override
  Future<Player> signIn({required String email, required String password}) =>
      throw const AuthException(
        AuthErrorType.wrongCredentials,
        'Wrong email or password.',
      );
}

void main() {
  test('AVM-01 failed login shows the error and stops loading', () async {
    final viewModel = AuthViewModel(_WrongPasswordAuth());
    final loadingSeen = <bool>[];
    viewModel.addListener(() => loadingSeen.add(viewModel.isLoading));

    final ok = await viewModel.login('sara@test.com', 'bad');

    expect(ok, isFalse);
    expect(loadingSeen, [true, false]);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, 'Wrong email or password.');
  });
}
