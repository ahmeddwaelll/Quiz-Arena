import 'package:cloud_firestore/cloud_firestore.dart';

/// One player: an account that signed in on this phone (guests too).
class Player {
  const Player({
    required this.id,
    required this.nickname,
    this.email,
    required this.isGuest,
    required this.createdAt,
  });

  final String id; // the Firebase uid
  final String nickname; // 'Guest' for guests
  final String? email; // null for guests
  final bool isGuest;
  final DateTime createdAt;

  /// Player → a row of the phone database (SQLite `players` table).
  /// SQLite has no bool or DateTime, so they are stored as numbers.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nickname': nickname,
      'email': email,
      'is_guest': isGuest ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  /// A `players/<uid>` document from Firestore → Player.
  /// Firestore keeps dates as a Timestamp. If a field is missing, a safe
  /// default is used instead of crashing.
  factory Player.fromFirestore(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    return Player(
      id: id,
      nickname: data['nickname'] as String? ?? 'Player',
      email: data['email'] as String?,
      isGuest: false,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
    );
  }

  /// A row of the phone database → Player.
  factory Player.fromMap(Map<String, Object?> map) {
    return Player(
      id: map['id'] as String,
      nickname: map['nickname'] as String,
      email: map['email'] as String?,
      isGuest: map['is_guest'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
