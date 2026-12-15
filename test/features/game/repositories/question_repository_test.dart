import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';
import 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/repositories/question_repository.dart';
import 'package:quiz_arena/features/packs/repositories/pack_repository.dart';

import '../../../helpers/fake_firebase.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

// Question n as the API sends it (url3986-encoded).
Map<String, Object?> apiQuestion(int n) => {
  'type': 'multiple',
  'difficulty': 'easy',
  'category': Uri.encodeComponent('General Knowledge'),
  'question': Uri.encodeComponent('Question $n?'),
  'correct_answer': 'Right',
  'incorrect_answers': ['Wrong1', 'Wrong2', 'Wrong3'],
};

const solo = GameConfig(mode: GameMode.solo, categoryId: 9);

void main() {
  late AppDatabase appDb;
  late FakeHttpAdapter adapter;
  late QuestionRepository repo;

  setUp(() async {
    appDb = await openTestDatabase();
    adapter = FakeHttpAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://opentdb.com'))
      ..httpClientAdapter = adapter;
    final firestore = FakeFirebaseFirestore();
    final packs = PackRepository(
      appDb,
      firestore,
      FakeAuthRepository(db: appDb),
      PlayerRepository(firestore),
    );
    repo = QuestionRepository(
      dio,
      appDb,
      ChallengeRepository(firestore),
      packs,
    );

    final db = await appDb.database;
    await db.insert('categories', {'id': 9, 'name': 'General Knowledge'});
  });
  tearDown(() => appDb.close());

  // Puts [count] unused questions of category 9 in the cache.
  Future<void> fillCache(int count) async {
    final db = await appDb.database;
    for (var i = 0; i < count; i++) {
      await db.insert('cached_questions', {
        'category_id': 9,
        'category': 'General Knowledge',
        'difficulty': 'easy',
        'text': 'Cached $i',
        'options': '["A","B","C","D"]',
        'correct_index': 0,
        'used': 0,
        'fetched_at': 0,
      });
    }
  }

  // One offline game: the next request fails with "no internet".
  Future<List<String>> playOffline() async {
    adapter.fail(DioExceptionType.connectionError);
    final questions = await repo.loadQuestions(solo);
    return questions.map((q) => q.text).toList();
  }

  test('QR-01 online: 10 questions, all cached as used', () async {
    adapter.reply({
      'response_code': 0,
      'results': [for (var i = 0; i < 10; i++) apiQuestion(i)],
    });

    final questions = await repo.loadQuestions(solo);

    expect(questions.length, 10);
    expect(questions.first.text, 'Question 0?');
    final rows = await (await appDb.database).query('cached_questions');
    expect(rows.length, 10);
    expect(rows.every((row) => row['used'] == 1), isTrue);
  });

  test('QR-04 offline: game 2 repeats no question of game 1', () async {
    await fillCache(20);

    final game1 = await playOffline();
    final game2 = await playOffline();

    expect(game2.where(game1.contains), isEmpty);
  });

  test('QR-05 offline, 12 cached: game 2 gets the 2 unused ones', () async {
    await fillCache(12);

    final game1 = await playOffline();
    final all = [for (var i = 0; i < 12; i++) 'Cached $i'];
    final leftOver = all.where((text) => !game1.contains(text)).toList();
    final game2 = await playOffline();

    expect(leftOver.length, 2);
    expect(game2.length, 10);
    expect(game2.toSet().length, 10);
    expect(game2, containsAll(leftOver));
  });
}
