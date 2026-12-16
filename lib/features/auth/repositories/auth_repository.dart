import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../models/auth_exception.dart';
import '../models/player.dart';

/// The only class that talks to Firebase for accounts.
/// Pages and view-models ask this class, never Firebase directly.
///
/// The signed-in player is also kept in the phone database (`players`),
/// so the app starts offline and every saved match has its player row.
///
/// Every failure is thrown as an [AuthException] with a friendly message.
class AuthRepository {
  // Firebase and the database are given from outside, so tests can pass fakes.
  AuthRepository(this._auth, this._firestore, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final AppDatabase _db;

  /// The signed-in player, or null when nobody is signed in.
  Player? currentPlayer;

  /// At app start: Firebase remembers the sign-in, so if a user is still
  /// there, take their profile from the phone (works offline), or else
  /// from Firestore.
  Future<Player?> restoreSession() async {
    final User? user = _auth.currentUser;
    if (user == null) return null;
    final Player? saved = await _localPlayer(user.uid);
    if (saved != null) return currentPlayer = saved;
    return _remember(await _loadPlayer(user));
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
      final User user = credential.user!;
      try {
        return await _remember(await _loadPlayer(user));
      } on AuthException {
        // The profile couldn't be read (e.g. offline): use the saved one.
        final Player? saved = await _localPlayer(user.uid);
        if (saved == null) rethrow;
        return currentPlayer = saved;
      }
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

    return _remember(
      Player(
        id: user.uid,
        nickname: name,
        email: email,
        isGuest: false,
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Anonymous sign-in. The guest gets a uid but no email.
  /// No Firestore profile, but a phone row: their matches point to it.
  Future<Player> signInAsGuest() async {
    try {
      final credential = await _auth.signInAnonymously();
      return await _remember(_guest(credential.user!));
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

  /// Saves [player] on the phone (insert or replace) and makes it current.
  Future<Player> _remember(Player player) async {
    try {
      final db = await _db.database;
      await db.insert(
        'players',
        player.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on DatabaseException {
      throw _unknown;
    }
    return currentPlayer = player;
  }

  /// The player saved on the phone, or null if this uid has no row.
  Future<Player?> _localPlayer(String uid) async {
    try {
      final db = await _db.database;
      final rows = await db.query(
        'players',
        where: 'id = ?',
        whereArgs: [uid],
        limit: 1,
      );
      return rows.isEmpty ? null : Player.fromMap(rows.first);
    } on DatabaseException {
      throw _unknown;
    }
  }

  static const _unknown = AuthException(
    AuthErrorType.unknown,
    'Something went wrong. Please try again.',
  );

  Player _guest(User user) {
    return Player(
      id: user.uid,
      nickname: 'Guest',
      isGuest: true,
      createdAt: DateTime.now(),
    );
  }
}
