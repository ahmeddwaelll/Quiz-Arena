import 'package:flutter/foundation.dart';

import '../models/auth_exception.dart';
import '../repositories/auth_repository.dart';

/// The "brain" of the auth pages (Login, Register, Password recovery).
///
/// The pages draw the screen and forward taps here. This class keeps the
/// state, asks the repository, and calls notifyListeners() so the page redraws.
/// Typed text is NOT here: it stays in each page's TextEditingControllers.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._auth);

  final AuthRepository _auth;

  /// true = password shown as dots (the eye button flips it).
  bool obscurePassword = true;

  /// true while waiting for Firebase: the button shows a spinner.
  bool isLoading = false;

  /// true after the reset email was sent: the page shows "Check your inbox".
  bool resetEmailSent = false;

  /// The last error to show under the form, or null when there is none.
  String? errorMessage;

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  // Each action returns true when it worked, so the page can navigate.
  Future<bool> login(String email, String password) {
    return _run(() => _auth.signIn(email: email, password: password));
  }

  Future<bool> register(String email, String password, String nickname) {
    return _run(
      () =>
          _auth.register(email: email, password: password, nickname: nickname),
    );
  }

  Future<bool> continueAsGuest() {
    return _run(_auth.signInAsGuest);
  }

  Future<bool> sendResetLink(String email) async {
    final bool sent = await _run(() => _auth.sendPasswordReset(email));
    if (sent) {
      resetEmailSent = true;
      notifyListeners();
    }
    return sent;
  }

  /// The same steps for every action: spinner on, try, keep the error,
  /// spinner off.
  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null; // clear the old error
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      // Runs after success and after an error, so the spinner never sticks.
      isLoading = false;
      notifyListeners();
    }
  }
}
