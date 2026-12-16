import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/sync/connectivity_service.dart';
import 'package:quiz_arena/core/sync/pending_score.dart';
import 'package:quiz_arena/core/sync/sync_service.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/models/game_result.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';
import 'package:quiz_arena/features/game/repositories/question_repository.dart';
import 'package:quiz_arena/features/leaderboard/repositories/leaderboard_repository.dart';

import '../../helpers/fake_firebase.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/fakes.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/test_database.dart';
import '../../helpers/test_dio.dart';

class _Board extends LeaderboardRepository {
  _Board(super.firestore);
  bool offline = true;

  @override
  Future<bool> uploadScore(PendingScore score) async {
    if (offline) throw Exception('No internet connection');
    return super.uploadScore(score);
  }
}

void main() {
  test('INT-02 restored player uploads a Sunday match exactly once', () async {
    final database = await openTestDatabase();
    addTearDown(database.close);
    final db = await database.database;
    await db.insert('players', samplePlayer.toMap());
    final store = FakeFirebaseFirestore();
    final auth = AuthRepository(fakeAuth(), store, database);
    expect((await auth.restoreSession())?.nickname, samplePlayer.nickname);
    final challenges = ChallengeRepository(store);
    const config = GameConfig(mode: GameMode.solo);
    final cached = sampleQuestions(config.questionCount);
    for (final question in cached) {
      await db.insert('cached_questions', {
        'category': question.category,
        'difficulty': question.difficulty,
        'text': question.text,
        'options': jsonEncode(question.options),
        'correct_index': question.correctIndex,
        'fetched_at': 0,
      });
    }
    final adapter = FakeHttpAdapter()..fail(DioExceptionType.connectionError);
    final dio = createTestDio(adapter, withInterceptors: false);
    addTearDown(dio.close);
    final questions = await QuestionRepository(
      dio,
      database,
      challenges,
      FakePackRepository(),
    ).loadQuestions(config);
    expect(adapter.requests.single.path, '/api.php');
    expect(
      questions.map((q) => q.text),
      unorderedEquals(cached.map((q) => q.text)),
    );
    final matches = MatchRepository(database, auth);
    await matches.save(
      GameResult(
        id: 'offline',
        playedAt: DateTime(2026, 12, 13, 23, 59),
        config: config,
        answers: [
          for (final q in questions)
            AnswerRecord(
              question: q,
              chosenIndex: 0,
              timeTaken: const Duration(seconds: 3),
            ),
        ],
        scores: const {'You': 300},
      ),
    );
    final network = FakeConnectivity();
    addTearDown(network.changes.close);
    final board = _Board(store);
    final sync = SyncService(
      database,
      ConnectivityService(network),
      board,
      challenges,
      matches,
      auth,
    );
    addTearDown(sync.dispose);
    sync.start();
    await sync.syncNow();
    final row = (await db.query('pending_scores')).single;
    expect(row['attempts'], 1);
    expect(row['week_id'], '2026-12-07');
    final score = store.doc('scores/offline');
    expect((await score.get()).exists, isFalse);
    board.offline = false;
    network.changes.add([ConnectivityResult.wifi]);
    final elapsed = Stopwatch()..start();
    while (await sync.pendingCount() != 0 &&
        elapsed.elapsed < const Duration(seconds: 3)) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(await sync.pendingCount(), 0);
    final uploaded = (await score.get()).data()!;
    expect(uploaded['weekId'], '2026-12-07');
    expect(uploaded['score'], 300);
    // Simulate an acknowledged upload whose local delete was lost.
    await db.insert('pending_scores', row);
    await sync.syncNow();
    expect(await sync.pendingCount(), 0);
    expect((await score.get()).data(), uploaded);
    final global = (await store.doc('leaderboard_global/u1').get()).data()!;
    final weekly =
        (await store.doc('leaderboard_weekly/2026-12-07/entries/u1').get())
            .data()!;
    expect(global['totalScore'], 300);
    expect(global['gamesPlayed'], 1);
    expect(weekly['gamesPlayed'], 1);
    expect(weekly['bestScore'], 300);
  });
}
