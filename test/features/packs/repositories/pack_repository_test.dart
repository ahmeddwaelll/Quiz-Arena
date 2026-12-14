import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/packs/models/question_pack.dart';
import 'package:quiz_arena/features/packs/repositories/pack_repository.dart';

import '../../../helpers/fake_firebase.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/test_database.dart';

Question q(int n) => Question(
  text: 'Question $n',
  options: ['A$n', 'B$n', 'C$n', 'D$n'],
  correctIndex: n % 4,
  category: '',
  difficulty: '',
);

final newPack = QuestionPack(
  id: '', // empty = new
  name: 'Space Facts',
  description: 'Planets and stars',
  category: 'Science & Nature',
  questionCount: 0,
  authorId: '',
  author: '',
  isMine: true,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  late AppDatabase appDb;
  late PackRepository repo;

  setUp(() async {
    appDb = await openTestDatabase();
    final firestore = FakeFirebaseFirestore();
    repo = PackRepository(
      appDb,
      firestore,
      FakeAuthRepository(db: appDb),
      PlayerRepository(firestore),
    );
  });
  tearDown(() => appDb.close());

  Future<int> count(String table) async =>
      (await (await appDb.database).query(table)).length;

  test(
    'PK-01 savePack stores a new pack and its 5 questions in order',
    () async {
      final saved = await repo.savePack(newPack, [
        for (var i = 0; i < 5; i++) q(i),
      ]);

      expect(saved.id, isNotEmpty);
      expect(saved.authorId, 'u1');
      expect(saved.author, 'sara');
      expect(await count('question_packs'), 1);

      final rows = await (await appDb.database).query(
        'pack_questions',
        orderBy: 'position',
      );
      expect(rows.map((r) => r['text']), [
        for (var i = 0; i < 5; i++) 'Question $i',
      ]);

      final mine = await repo.myPacks();
      expect(mine.single.name, 'Space Facts');
      expect(mine.single.questionCount, 5);
      expect(await repo.sharedPacks(), isEmpty);
    },
  );

  test(
    'PK-02 saving again with one question less keeps the same pack',
    () async {
      final saved = await repo.savePack(newPack, [
        for (var i = 0; i < 5; i++) q(i),
      ]);
      final again = await repo.savePack(saved, [
        for (var i = 0; i < 4; i++) q(i),
      ]);

      expect(again.id, saved.id);
      expect(again.createdAt, saved.createdAt);
      expect(await count('question_packs'), 1);
      expect(await count('pack_questions'), 4);
      expect((await repo.myPacks()).single.questionCount, 4);
    },
  );

  test(
    'PK-03 an incomplete question is rejected and nothing is saved',
    () async {
      final duplicate = Question(
        text: 'Capital of Egypt?',
        options: ['Cairo', 'cairo', 'Giza', 'Luxor'],
        correctIndex: 0,
        category: '',
        difficulty: '',
      );

      await expectLater(
        repo.savePack(newPack, [q(0), duplicate]),
        throwsA(
          isA<PackException>().having(
            (e) => e.message,
            'message',
            contains('Question 2'),
          ),
        ),
      );
      await expectLater(
        repo.savePack(newPack, [
          Question(
            text: '  ',
            options: ['a', 'b', 'c', 'd'],
            correctIndex: 0,
            category: '',
            difficulty: '',
          ),
        ]),
        throwsA(isA<PackException>()),
      );
      expect(await count('question_packs'), 0);
      expect(await count('pack_questions'), 0);
    },
  );

  test('PK-04 deletePack removes the pack and its questions', () async {
    final saved = await repo.savePack(newPack, [
      for (var i = 0; i < 5; i++) q(i),
    ]);
    await repo.deletePack(saved.id);

    expect(await count('question_packs'), 0);
    expect(await count('pack_questions'), 0);
  });

  test('PK-05 getQuestions gives the pack category, in order', () async {
    final saved = await repo.savePack(newPack, [
      for (var i = 0; i < 5; i++) q(i),
    ]);
    final questions = await repo.getQuestions(saved.id);

    expect(questions.map((x) => x.text), [
      for (var i = 0; i < 5; i++) 'Question $i',
    ]);
    expect(questions[1].options, ['A1', 'B1', 'C1', 'D1']);
    expect(questions[1].correctIndex, 1);
    expect(questions.every((x) => x.category == 'Science & Nature'), isTrue);
    expect(questions.first.difficulty, 'custom');
  });
}
