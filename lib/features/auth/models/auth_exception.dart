import 'package:firebase_auth/firebase_auth.dart';

/// Which auth error happened (code can check it).
enum AuthErrorType {
  wrongCredentials,
  emailInUse,
  weakPassword,
  invalidEmail,
  nicknameTaken,
  noInternet,
  tooManyRequests,
  unknown,
}

/// An auth error with a friendly message the page shows as it is.
class AuthException implements Exception {
  const AuthException(this.type, this.message);

  final AuthErrorType type;
  final String message;

  /// Firebase gives a code like 'invalid-credential': turn it into
  /// our type and a message for the user.
  static AuthException fromFirebase(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return const AuthException(
          AuthErrorType.wrongCredentials,
          'Wrong email or password.',
        );
      case 'email-already-in-use':
        return const AuthException(
          AuthErrorType.emailInUse,
          'An account with this email already exists.',
        );
      case 'weak-password':
        return const AuthException(
          AuthErrorType.weakPassword,
          'Password must be at least 6 characters.',
        );
      case 'invalid-email':
        return const AuthException(
          AuthErrorType.invalidEmail,
          'Enter a valid email.',
        );
      case 'network-request-failed':
        return const AuthException(
          AuthErrorType.noInternet,
          'No internet connection.',
        );
      case 'too-many-requests':
        return const AuthException(
          AuthErrorType.tooManyRequests,
          'Too many attempts. Try again later.',
        );
      default:
        return const AuthException(
          AuthErrorType.unknown,
          'Something went wrong. Please try again.',
        );
    }
  }

  /// Firestore errors: 'unavailable' means no connection.
  static AuthException fromFirestore(FirebaseException e) {
    if (e.code == 'unavailable') {
      return const AuthException(
        AuthErrorType.noInternet,
        'No internet connection.',
      );
    }
    return const AuthException(
      AuthErrorType.unknown,
      'Something went wrong. Please try again.',
    );
  }

  /// Our own check (not a Firebase code): the nickname is already used.
  static const nicknameTaken = AuthException(
    AuthErrorType.nicknameTaken,
    'This nickname is taken. Try another one.',
  );
}
