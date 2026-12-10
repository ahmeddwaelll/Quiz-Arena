import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/auth_exception.dart';
import '../models/player.dart';

/// Finds other players, e.g. a friend to challenge or to share a pack with.
class PlayerRepository {
  PlayerRepository(this._firestore);

  final FirebaseFirestore _firestore;

  /// The player with this nickname, or null if nobody has it.
  /// "  Sara " and "SARA" both find "sara". Guests have no nickname
  /// document, so they are never found.
  Future<Player?> findByNickname(String nickname) async {
    final String name = nickname.trim().toLowerCase();
    try {
      final nicknameDoc =
          await _firestore.collection('nicknames').doc(name).get();
      if (!nicknameDoc.exists) return null;

      final String uid = nicknameDoc.data()!['uid'] as String;
      final playerDoc = await _firestore.collection('players').doc(uid).get();
      return Player.fromFirestore(uid, playerDoc.data() ?? {});
    } on FirebaseException catch (e) {
      throw AuthException.fromFirestore(e);
    }
  }
}
