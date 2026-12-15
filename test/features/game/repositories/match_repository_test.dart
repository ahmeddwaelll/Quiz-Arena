import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/models/game_result.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/sample_data.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase appDb;

  setUp(() async {
    appDb = await openTestDatabase();
    // matches.player_id must point to a saved player.
    await (await appDb.database).insert('players', samplePlayer.toMap());
  });
  tearDown(() => appDb.close());

  Future<List<Map<String, Object?>>> rows(String table) async =>
      (await appDb.database).query(table);

  test('MR-01 a solo game: match, 10 answers and a pending score', () async {
    final result = GameResult(
      id: 'm1',
      playedAt: DateTime(2026, 12, 15),
      config: const GameConfig(mode: GameMode.solo),
      answers: [
        for (var i = 0; i < 10; i++)
          AnswerRecord(
            question: Question(
              text: 'Question $i',
              options: const ['A', 'B', 'C', 'D'],
              correctIndex: 0,
              category: 'History',
              difficulty: 'easy',
            ),
            chosenIndex: 0,
            timeTaken: const Duration(seconds: 5),
          ),
      ],
      scores: const {'You': 120},
    );

    await MatchRepository(appDb, FakeAuthRepository(db: appDb)).save(result);

    final matches = await rows('matches');
    expect(matches.length, 1);
    expect(matches.first['score'], 120);
    expect((await rows('match_answers')).length, 10);
    final pending = await rows('pending_scores');
    expect(pending.length, 1);
    expect(pending.first['upload_score'], 1);
  });
}
