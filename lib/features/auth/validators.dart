/// The checks for the auth form fields (Login, Register, Password recovery).
///
/// Each check gets the typed text and returns:
///   null     → the text is OK
///   a String → the error shown under the field
/// Use without (): `validator: Validators.validateEmail`
class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty || !value.contains('@')) {
      return 'Enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'At least 6 characters';
    }
    return null;
  }

  static String? validateNickname(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nickname is required';
    }
    if (value.length < 3 || value.length > 15) {
      return '3–15 characters';
    }
    return null;
  }

  /// Needs the other password too, so the page calls it like this:
  /// `validator: (v) => Validators.validateConfirmPassword(v, _passwordController.text)`
  static String? validateConfirmPassword(String? value, String password) {
    if (value != password) {
      return "Passwords don't match";
    }
    return null;
  }
}
