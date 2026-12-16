import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/models/game_result.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';
import 'package:quiz_arena/features/profile/repositories/profile_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/test_database.dart';

void main() {
  late FakeAuthRepository auth;
  late ProfileRepository profile;
  late MatchRepository matches;
  setUp(() async {
    final db = await openTestDatabase();
    addTearDown(db.close);
    for (final player in [samplePlayer, sampleGuest]) {
      await (await db.database).insert('players', player.toMap());
    }
    auth = FakeAuthRepository(db: db);
    profile = ProfileRepository(db, auth);
    matches = MatchRepository(db, auth);
  });
  Future<void> save(
    int day,
    int correct, {
    GameMode mode = GameMode.solo,
    String category = 'History',
  }) async {
    final questions = sampleQuestions(4, category: category);
    await matches.save(
      GameResult(
        id: 'm$day',
        playedAt: DateTime(2026, 12, day),
        config: GameConfig(mode: mode, category: category),
        answers: [
          for (final (i, q) in questions.indexed)
            AnswerRecord(
              question: q,
              chosenIndex: i < correct ? i : (i + 1) % 4,
              timeTaken: Duration.zero,
            ),
        ],
        scores: {'You': correct * 100},
      ),
    );
  }

  test('PRO-01 stats across three solo matches', () async {
    expect((await profile.stats()).accuracyPercent, 0);
    await save(1, 1);
    await save(2, 3);
    await save(3, 2);
    final s = await profile.stats();
    expect(
      [s.gamesPlayed, s.accuracyPercent, s.bestStreak, s.bestScore],
      [3, 50, 3, 300],
    );
  });
  test('PRO-02 group answers and exclude pass and play', () async {
    await save(1, 1);
    await save(2, 3);
    await save(3, 4, category: 'Sports');
    await save(4, 0, mode: GameMode.passAndPlay);
    expect(
      {for (final c in await profile.categoryAccuracy()) c.category: c.percent},
      {'History': 50, 'Sports': 100},
    );
    expect((await profile.stats()).gamesPlayed, 3);
  });
  test('PRO-03 newest first with a limit', () async {
    await save(3, 2);
    await save(1, 1);
    await save(2, 3);
    expect((await profile.history(limit: 2)).map((m) => m.date.day), [3, 2]);
  });
  test('PRO-04 isolate players on one device', () async {
    await save(1, 1);
    auth.currentPlayer = sampleGuest;
    await save(2, 3, category: 'Sports');
    expect((await profile.history()).single.date.day, 2);
    auth.currentPlayer = samplePlayer;
    expect((await profile.stats()).bestScore, 100);
    expect((await profile.categoryAccuracy()).single.category, 'History');
    expect((await profile.history()).single.date.day, 1);
  });
}
