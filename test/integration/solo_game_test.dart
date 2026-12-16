import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';
import 'package:quiz_arena/features/game/repositories/question_repository.dart';
import 'package:quiz_arena/features/game/viewmodels/question_view_model.dart';

import '../helpers/fake_firebase.dart';
import '../helpers/fake_http_adapter.dart';
import '../helpers/fakes.dart';
import '../helpers/sample_data.dart';
import '../helpers/test_database.dart';
import '../helpers/test_dio.dart';

// One question as Open Trivia DB sends it with encode=url3986.
Map<String, Object> apiQuestion(int i) => {
  'type': 'multiple',
  'difficulty': 'easy',
  'category': Uri.encodeComponent('General Knowledge'),
  'question': Uri.encodeComponent('Question $i?'),
  'correct_answer': Uri.encodeComponent('Right $i'),
  'incorrect_answers': [
    for (final w in ['X', 'Y', 'Z']) Uri.encodeComponent('$w $i'),
  ],
};

void main() {
  late AppDatabase appDb;

  setUp(() async {
    appDb = await openTestDatabase();
    // matches.player_id must point to a saved player.
    await (await appDb.database).insert('players', samplePlayer.toMap());
  });
  tearDown(() => appDb.close());

  test('INT-01 solo game: answer all, saved in history and queued', () async {
    final adapter = FakeHttpAdapter()
      ..reply({'response_code': 0, 'token': 'abc'})
      ..reply({
        'response_code': 0,
        'results': [for (var i = 0; i < 10; i++) apiQuestion(i)],
      });
    final dio = createTestDio(adapter);
    addTearDown(dio.close);

    final auth = FakeAuthRepository(db: appDb);
    final sync = FakeSyncService(db: appDb);
    final vm = QuestionViewModel(
      const GameConfig(mode: GameMode.solo),
      QuestionRepository(
        dio,
        appDb,
        ChallengeRepository(FakeFirebaseFirestore()),
        FakePackRepository(),
      ),
      MatchRepository(appDb, auth),
      sync,
    );
    addTearDown(vm.dispose);

    // Start: questions come from the (fake) API.
    await vm.start();
    expect(vm.phase, GamePhase.playing);
    expect(vm.totalQuestions, 10);
    expect(adapter.requests.last.queryParameters['token'], 'abc');

    // Answer every question correctly.
    while (!vm.isFinished) {
      vm.selectAnswer(vm.currentQuestion.correctIndex);
      vm.next();
    }
    final result = await vm.finish();
    expect(vm.phase, GamePhase.finished);

    // Saved in history.
    final db = await appDb.database;
    final matches = await db.query('matches');
    expect(matches.length, 1);
    expect(matches.first['id'], result.id);
    expect(matches.first['player_id'], samplePlayer.id);
    expect(matches.first['correct_count'], 10);
    expect(matches.first['score'], result.scores['You']);
    expect((await db.query('match_answers')).length, 10);

    // Queued for the leaderboard, and a sync was asked for.
    final pending = await db.query('pending_scores');
    expect(pending.length, 1);
    expect(pending.first['match_id'], result.id);
    expect(pending.first['score'], result.scores['You']);
    expect(pending.first['upload_score'], 1);
    expect(sync.syncCalls, 1);
  });
}
