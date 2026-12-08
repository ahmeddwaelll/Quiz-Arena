import 'package:flutter/foundation.dart';

/// The "brain" of the auth pages (Login, Register, Password recovery).
///
/// The pages draw the screen and forward taps here. This class keeps the
/// state and calls notifyListeners() so the page redraws.
/// Typed text is NOT here: it stays in each page's TextEditingControllers.
class AuthViewModel extends ChangeNotifier {
  /// true = password shown as dots (the eye button flips it).
  bool obscurePassword = true;

  /// true while we "wait for the server": the button shows a spinner.
  bool isLoading = false;

  /// true after "Send reset link": the Recovery page shows "Check your inbox".
  bool resetEmailSent = false;

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  /// Fake server call for MS1: wait 1 second with a spinner.
  /// In MS2 this becomes the real Firebase sign-in / sign-up.
  Future<void> fakeSubmit() async {
    isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    isLoading = false;
    notifyListeners();
  }

  /// Fake "send reset email", then switch to the success message.
  Future<void> sendResetLink() async {
    await fakeSubmit();
    resetEmailSent = true;
    notifyListeners();
  }
}
