/// One row of the `pending_scores` table: something to upload once the
/// connection is back (the app's own offline queue).
///
/// Written by `MatchRepository.save` after a game, read and deleted by
/// `SyncService` once the upload worked.
class PendingScore {
  const PendingScore({
    this.id,
    required this.matchId,
    required this.playerId,
    required this.nickname,
    required this.score,
    required this.weekId,
    required this.uploadScore,
    this.challengeId,
    this.sendToId,
    this.sendToNickname,
    required this.createdAt,
    this.attempts = 0,
    this.lastError,
  });

  /// SQLite row id; null before the row is inserted.
  final int? id;

  /// Id of the finished game. Also the Firestore document id, so an upload
  /// that is retried can never count twice.
  final String matchId;

  final String playerId;
  final String nickname;
  final int score;

  /// Monday of the week the game was *played* (see `weekIdFor`), so a game
  /// played offline still counts for its own week.
  final String weekId;

  /// true = count this score on the leaderboards.
  final bool uploadScore;

  /// Set when the game answered a received challenge.
  final String? challengeId;

  /// Set when the game started a new challenge for this friend.
  final String? sendToId;
  final String? sendToNickname;

  final DateTime createdAt;

  /// How many uploads failed so far, and the last error message.
  final int attempts;
  final String? lastError;

  /// The row for `pending_scores`. Booleans are stored as 0/1 and times as
  /// milliseconds since epoch, like every table in the app.
  Map<String, Object?> toMap() => {
    // Left out before insert so SQLite picks the id (AUTOINCREMENT).
    if (id != null) 'id': id,
    'match_id': matchId,
    'player_id': playerId,
    'nickname': nickname,
    'score': score,
    'week_id': weekId,
    'upload_score': uploadScore ? 1 : 0,
    'challenge_id': challengeId,
    'send_to_id': sendToId,
    'send_to_nickname': sendToNickname,
    'created_at': createdAt.millisecondsSinceEpoch,
    'attempts': attempts,
    'last_error': lastError,
  };

  factory PendingScore.fromMap(Map<String, Object?> map) => PendingScore(
    id: map['id'] as int?,
    matchId: map['match_id'] as String,
    playerId: map['player_id'] as String,
    nickname: map['nickname'] as String,
    score: map['score'] as int,
    weekId: map['week_id'] as String,
    uploadScore: map['upload_score'] == 1,
    challengeId: map['challenge_id'] as String?,
    sendToId: map['send_to_id'] as String?,
    sendToNickname: map['send_to_nickname'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    attempts: map['attempts'] as int? ?? 0,
    lastError: map['last_error'] as String?,
  );
}
