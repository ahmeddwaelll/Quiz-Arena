import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/sync/pending_score.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/test_database.dart';

void main() {
  test('PEND-01 toMap then fromMap gives the same values', () {
    final original = PendingScore(
      id: 7,
      matchId: 'lq3k9x2a-7f3k',
      playerId: 'u1',
      nickname: 'sara',
      score: 820,
      weekId: '2026-12-07',
      uploadScore: true,
      challengeId: 'c1',
      sendToId: 'u2',
      sendToNickname: 'ezz',
      createdAt: DateTime.fromMillisecondsSinceEpoch(1765000000000),
      attempts: 2,
      lastError: 'No internet connection',
    );

    final map = original.toMap();
    expect(map['upload_score'], 1);
    expect(map['created_at'], 1765000000000);

    final copy = PendingScore.fromMap(map);
    expect(copy.id, original.id);
    expect(copy.matchId, original.matchId);
    expect(copy.playerId, original.playerId);
    expect(copy.nickname, original.nickname);
    expect(copy.score, original.score);
    expect(copy.weekId, original.weekId);
    expect(copy.uploadScore, isTrue);
    expect(copy.challengeId, original.challengeId);
    expect(copy.sendToId, original.sendToId);
    expect(copy.sendToNickname, original.sendToNickname);
    expect(copy.createdAt, original.createdAt);
    expect(copy.attempts, original.attempts);
    expect(copy.lastError, original.lastError);
  });

  test('PEND-01 a new row has no id, so SQLite picks one', () {
    final map = PendingScore(
      matchId: 'm1',
      playerId: 'u1',
      nickname: 'sara',
      score: 100,
      weekId: '2026-12-07',
      uploadScore: false,
      createdAt: DateTime(2026, 12, 11),
    ).toMap();

    expect(map.containsKey('id'), isFalse);
    expect(map['upload_score'], 0);
    expect(PendingScore.fromMap(map).attempts, 0);
  });

  test('PEND-02 a game can only be queued once', () async {
    final appDb = await openTestDatabase();
    addTearDown(appDb.close);
    final db = await appDb.database;

    // pending_scores.match_id points at a match, which points at a player.
    await db.insert('players', {
      'id': 'u1',
      'nickname': 'sara',
      'created_at': 0,
    });
    await db.insert('matches', {
      'id': 'm1',
      'player_id': 'u1',
      'mode': 'solo',
      'category': 'Any',
      'difficulty': 'easy',
      'score': 100,
      'scores': '[]',
      'correct_count': 1,
      'question_count': 10,
      'total_seconds': 60,
      'best_streak': 1,
      'played_at': 0,
    });

    final row = PendingScore(
      matchId: 'm1',
      playerId: 'u1',
      nickname: 'sara',
      score: 100,
      weekId: '2026-12-14',
      uploadScore: true,
      createdAt: DateTime(2026, 12, 14),
    ).toMap();

    await db.insert('pending_scores', row);
    await expectLater(
      db.insert('pending_scores', row),
      throwsA(isA<DatabaseException>()),
    );
    expect(
      await db.query(
        'pending_scores',
        where: 'match_id = ?',
        whereArgs: ['m1'],
      ),
      hasLength(1),
    );
  });
}
