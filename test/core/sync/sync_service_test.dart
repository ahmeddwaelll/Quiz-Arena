import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/core/sync/connectivity_service.dart';
import 'package:quiz_arena/core/sync/pending_score.dart';
import 'package:quiz_arena/core/sync/sync_service.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';
import 'package:quiz_arena/features/leaderboard/repositories/leaderboard_repository.dart';

import '../../helpers/fake_firebase.dart';
import '../../helpers/fakes.dart';
import '../../helpers/test_database.dart';

/// Counts each match once, like the real upload transaction (conflict 1).
class FakeLeaderboard extends LeaderboardRepository {
  FakeLeaderboard() : super(FakeFirebaseFirestore());

  final List<String> calls = [];
  final Set<String> counted = {};
  Object? error;

  @override
  Future<bool> uploadScore(PendingScore score) async {
    calls.add(score.matchId);
    if (error != null) throw error!;
    return counted.add(score.matchId);
  }
}

class FakeChallenges extends ChallengeRepository {
  FakeChallenges() : super(FakeFirebaseFirestore());

  bool attemptCounts = true;
  final List<String> attempts = [];
  final List<({String id, String toId, String category, int questions})>
  created = [];

  @override
  Future<bool> submitAttempt({
    required String challengeId,
    required String uid,
    required String matchId,
    required int score,
  }) async {
    attempts.add(challengeId);
    return attemptCounts;
  }

  @override
  Future<void> create({
    required String id,
    required Player from,
    required String toId,
    required String toNickname,
    required String category,
    required String difficulty,
    required List<Question> questions,
    required int fromScore,
  }) async {
    created.add((
      id: id,
      toId: toId,
      category: category,
      questions: questions.length,
    ));
  }
}

class FakeMatches extends MatchRepository {
  FakeMatches(super.db, super.auth);

  @override
  Future<List<Question>> getQuestions(String matchId) async => [
    for (var i = 0; i < 10; i++)
      Question(
        text: 'Q$i',
        options: const ['a', 'b', 'c', 'd'],
        correctIndex: 0,
        category: 'History',
        difficulty: 'easy',
      ),
  ];
}

void main() {
  late AppDatabase appDb;
  late AuthRepository auth;
  late FakeConnectivity network;
  late FakeLeaderboard leaderboard;
  late FakeChallenges challenges;
  late SyncService sync;

  setUp(() async {
    appDb = await openTestDatabase();
    auth = FakeAuthRepository(db: appDb);
    network = FakeConnectivity();
    leaderboard = FakeLeaderboard();
    challenges = FakeChallenges();
    sync = SyncService(
      appDb,
      ConnectivityService(network),
      leaderboard,
      challenges,
      FakeMatches(appDb, auth),
      auth,
    );
    final db = await appDb.database;
    await db.insert('players', {
      'id': 'u1',
      'nickname': 'sara',
      'created_at': 0,
    });
  });
  tearDown(() async {
    sync.dispose();
    await appDb.close();
  });

  // A finished game of u1 waiting in the queue.
  Future<void> queue(
    String matchId, {
    String? challengeId,
    String? sendToId,
    int createdAt = 0,
  }) async {
    final db = await appDb.database;
    await db.insert('matches', {
      'id': matchId,
      'player_id': 'u1',
      'mode': 'solo',
      'category': 'History',
      'difficulty': 'easy',
      'score': 500,
      'scores': '[500]',
      'correct_count': 5,
      'question_count': 10,
      'total_seconds': 60,
      'best_streak': 3,
      'played_at': 0,
    });
    await db.insert(
      'pending_scores',
      PendingScore(
        matchId: matchId,
        playerId: 'u1',
        nickname: 'sara',
        score: 500,
        weekId: '2026-12-14',
        uploadScore: true,
        challengeId: challengeId,
        sendToId: sendToId,
        sendToNickname: sendToId == null ? null : 'ezz',
        createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
      ).toMap(),
    );
  }

  Future<List<Map<String, Object?>>> pending() async =>
      (await appDb.database).query('pending_scores');

  test(
    'SYN-01 two rows are uploaded once each and the queue empties',
    () async {
      await queue('m2', createdAt: 2);
      await queue('m1', createdAt: 1);

      await sync.syncNow();

      expect(leaderboard.calls, ['m1', 'm2']); // oldest first
      expect(await pending(), isEmpty);
      expect(await sync.pendingCount(), 0);
    },
  );

  test('SYN-02 a network error keeps the row and stops the loop', () async {
    await queue('m1', createdAt: 1);
    await queue('m2', createdAt: 2);
    leaderboard.error = Exception('No internet connection.');

    await sync.syncNow();

    expect(leaderboard.calls, ['m1']); // m2 not even tried
    final rows = await pending();
    expect(rows, hasLength(2));
    expect(rows.first['attempts'], 1);
    expect(rows.first['last_error'], 'No internet connection.');
    expect(await sync.pendingCount(), 2);
  });

  test('SYN-03 coming back online syncs by itself', () async {
    await queue('m1');
    leaderboard.error = Exception('No internet connection.');
    sync.start(); // first try fails: offline
    await sync.syncNow(); // joins the in-flight startup sync
    expect((await pending()).single['attempts'], 1);

    leaderboard.error = null;
    network.changes.add([ConnectivityResult.wifi]);
    // Wait for the automatic retry to finish its SQLite delete.
    final elapsed = Stopwatch()..start();
    while ((await pending()).isNotEmpty &&
        elapsed.elapsed < const Duration(seconds: 3)) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }

    expect(await pending(), isEmpty);
    expect(leaderboard.counted, {'m1'});
  });

  test('SYN-04 two syncNow calls at once run one sync', () async {
    await queue('m1');

    final first = sync.syncNow();
    final second = sync.syncNow();
    await Future.wait([first, second]);

    expect(identical(first, second), isTrue);
    expect(leaderboard.calls, ['m1']);
  });

  test('SYN-05 an attempt that does not count is not uploaded', () async {
    await queue('m1', challengeId: 'c1');
    challenges.attemptCounts = false;

    await sync.syncNow();

    expect(challenges.attempts, ['c1']);
    expect(leaderboard.calls, isEmpty);
    expect(await pending(), isEmpty);
  });

  test('SYN-06 a row with send_to_id creates the challenge', () async {
    await queue('m1', sendToId: 'u2');

    await sync.syncNow();

    expect(challenges.created.single.id, 'm1');
    expect(challenges.created.single.toId, 'u2');
    expect(challenges.created.single.category, 'History');
    expect(challenges.created.single.questions, 10);
    expect(leaderboard.calls, ['m1']);
  });

  test('SYN-07 a retry after a lost delete is not counted twice', () async {
    await queue('m1');
    await sync.syncNow();

    // As if the upload worked but the delete never happened.
    final db = await appDb.database;
    await db.insert(
      'pending_scores',
      PendingScore(
        matchId: 'm1',
        playerId: 'u1',
        nickname: 'sara',
        score: 500,
        weekId: '2026-12-14',
        uploadScore: true,
        createdAt: DateTime(2026),
      ).toMap(),
    );
    await sync.syncNow();

    expect(leaderboard.calls, ['m1', 'm1']);
    expect(leaderboard.counted, {'m1'}); // counted once
    expect(await pending(), isEmpty);
  });

  test('SYN-08 signed out uploads nothing', () async {
    await queue('m1');
    auth.currentPlayer = null;

    await sync.syncNow();

    expect(leaderboard.calls, isEmpty);
    expect(await pending(), hasLength(1));
  });
}
