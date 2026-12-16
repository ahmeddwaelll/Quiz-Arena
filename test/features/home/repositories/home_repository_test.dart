import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/home/repositories/home_repository.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/sample_data.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late HomeRepository repo;
  final now = DateTime(2026, 12, 15, 10);

  setUp(() async {
    db = await openTestDatabase();
    await (await db.database).insert('players', samplePlayer.toMap());
    repo = HomeRepository(db, FakeAuthRepository(db: db));
  });

  tearDown(() => db.close());

  Future<void> addMatch(
      String id,
      DateTime playedAt, {
        required int score,
        required bool daily,
      }) async {
    await (await db.database).insert('matches', {
      'id': id,
      'player_id': samplePlayer.id,
      'mode': 'solo',
      'category': 'Any category',
      'difficulty': 'medium',
      'score': score,
      'scores': '[]',
      'correct_count': 7,
      'question_count': 10,
      'total_seconds': 120,
      'best_streak': 3,
      'is_daily': daily ? 1 : 0,
      'played_at': playedAt.millisecondsSinceEpoch,
    });
  }

  test('HOME-05 a daily match saved today gives its score', () async {
    await addMatch('m1', DateTime(2026, 12, 15, 9), score: 820, daily: true);

    final summary = await repo.getSummary(now);

    expect(summary.dailyScore, 820);
    expect(summary.streakDays, 1);
  });

  test('HOME-05 a daily match from yesterday only gives null', () async {
    await addMatch('m2', DateTime(2026, 12, 14, 22), score: 640, daily: true);

    final summary = await repo.getSummary(now);

    expect(summary.dailyScore, isNull);
    expect(summary.streakDays, 1);
  });

  test('HOME-05 a normal game today does not count as the daily', () async {
    await addMatch('m3', DateTime(2026, 12, 15, 9), score: 500, daily: false);

    final summary = await repo.getSummary(now);

    expect(summary.dailyScore, isNull);
    expect(summary.weekPlayed[1], isTrue);
  });

  test('HOME-10 no signed-in player gives an empty summary', () async {
    final signedOut = HomeRepository(
      db,
      FakeAuthRepository(db: db, signedIn: false),
    );

    final summary = await signedOut.getSummary(now);

    expect(summary.streakDays, 0);
    expect(summary.dailyScore, isNull);
    expect(summary.weekPlayed, everyElement(isFalse));
  });
}