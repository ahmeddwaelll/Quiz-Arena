import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/auth_exception.dart';
import '../models/player.dart';

/// The only class that talks to Firebase for accounts.
/// Pages and view-models ask this class, never Firebase directly.
///
/// Every failure is thrown as an [AuthException] with a friendly message.
// ponytail: Firebase only for now. Save the player in SQLite too when
// the app database exists, so restoreSession also works fully offline.
class AuthRepository {
  // Firebase is given from outside, so tests can pass fakes.
  AuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// The signed-in player, or null when nobody is signed in.
  Player? currentPlayer;

  /// At app start: Firebase remembers the sign-in,
  /// so if a user is still there, load their profile.
  Future<Player?> restoreSession() async {
    final User? user = _auth.currentUser;
    if (user == null) return null;
    return currentPlayer = await _loadPlayer(user);
  }

  Future<Player> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return currentPlayer = await _loadPlayer(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  /// Creates the account, then claims the nickname so no one else has it.
  Future<Player> register({
    required String email,
    required String password,
    required String nickname,
  }) async {
    final UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
    final User user = credential.user!;
    final String name = nickname.trim();

    // A transaction makes "is it free? then take it"
    // one step, so two people can't take the same nickname at once.
    // Small letters, so "SARA" and "sara" count as the same nickname.
    final bool claimed;
    try {
      claimed = await _firestore.runTransaction((transaction) async {
        final nicknameDoc = _firestore
            .collection('nicknames')
            .doc(name.toLowerCase());
        if ((await transaction.get(nicknameDoc)).exists) return false;

        transaction.set(nicknameDoc, {'uid': user.uid});
        transaction.set(_firestore.collection('players').doc(user.uid), {
          'nickname': name,
          'nicknameLower': name.toLowerCase(),
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return true;
      });
    } on FirebaseException catch (e) {
      await user.delete(); // undo the account, so the email is free again
      throw AuthException.fromFirestore(e);
    }

    if (!claimed) {
      await user.delete(); // undo the account, so the email is free again
      throw AuthException.nicknameTaken;
    }

    return currentPlayer = Player(
      id: user.uid,
      nickname: name,
      email: email,
      isGuest: false,
      createdAt: DateTime.now(),
    );
  }

  /// Anonymous sign-in. The guest gets a uid but no email.
  Future<Player> signInAsGuest() async {
    try {
      final credential = await _auth.signInAnonymously();
      return currentPlayer = _guest(credential.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  /// Firebase sends the real "reset your password" email.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebase(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    currentPlayer = null;
  }

  /// Builds the Player of a signed-in Firebase user.
  Future<Player> _loadPlayer(User user) async {
    if (user.isAnonymous) return _guest(user);
    try {
      final doc = await _firestore.collection('players').doc(user.uid).get();
      return Player.fromFirestore(user.uid, doc.data() ?? {});
    } on FirebaseException catch (e) {
      throw AuthException.fromFirestore(e);
    }
  }

  Player _guest(User user) {
    return Player(
      id: user.uid,
      nickname: 'Guest',
      isGuest: true,
      createdAt: DateTime.now(),
    );
  }
}
