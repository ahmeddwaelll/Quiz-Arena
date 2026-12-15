import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/packs/models/question_pack.dart';
import 'package:quiz_arena/features/packs/repositories/pack_repository.dart';

import '../../../helpers/fake_firebase.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/sample_data.dart';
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
  late FakeFirebaseFirestore firestore;

  setUp(() async {
    appDb = await openTestDatabase();
    firestore = FakeFirebaseFirestore();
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

  group('sharing', () {
    // A friend with an account, found by findByNickname.
    Future<void> addPlayer(String uid, String nickname) async {
      await firestore.collection('nicknames').doc(nickname).set({'uid': uid});
      await firestore.collection('players').doc(uid).set({
        'nickname': nickname,
      });
    }

    Future<void> addSharedPack(String code, List<String> sharedWith) =>
        firestore.collection('shared_packs').doc(code).set({
          'name': 'Football Legends',
          'description': 'World Cups',
          'category': 'Sports',
          'authorId': 'u2',
          'authorNickname': 'ezz',
          'questions': [
            for (var i = 0; i < 5; i++)
              {
                'text': 'Question $i',
                'options': ['A$i', 'B$i', 'C$i', 'D$i'],
                'correctIndex': 0,
              },
          ],
          'sharedWith': sharedWith,
        });

    test(
      'PK-06 share writes the pack to Firestore and keeps the code',
      () async {
        await addPlayer('u2', 'ezz');
        await addPlayer('u3', 'resha');
        final pack = await repo.savePack(newPack, [
          for (var i = 0; i < 5; i++) q(i),
        ]);

        final code = await repo.share(pack.id, [' Ezz ']);
        expect(code, matches(RegExp(r'^QA-[A-HJ-NP-Z2-9]{4}$')));

        final doc = (await firestore.collection('shared_packs').doc(code).get())
            .data()!;
        expect(doc['authorId'], 'u1');
        expect(doc['authorNickname'], 'sara');
        expect(doc['sharedWith'], ['u2']);
        expect((doc['questions'] as List).length, 5);
        expect((doc['questions'] as List).first, {
          'text': 'Question 0',
          'options': ['A0', 'B0', 'C0', 'D0'],
          'correctIndex': 0,
        });
        expect((await repo.myPacks()).single.shareCode, code);

        // Sharing again keeps the code and adds the new friend.
        expect(await repo.share(pack.id, ['resha']), code);
        final again = await firestore
            .collection('shared_packs')
            .doc(code)
            .get();
        expect(again.data()!['sharedWith'], ['u2', 'u3']);
      },
    );

    test('PK-07 unknown nickname or guest gets the right message', () async {
      final pack = await repo.savePack(newPack, [q(0)]);
      await expectLater(
        repo.share(pack.id, ['nobody']),
        throwsA(
          isA<PackException>().having(
            (e) => e.message,
            'message',
            "No player called 'nobody'",
          ),
        ),
      );

      final guestRepo = PackRepository(
        appDb,
        firestore,
        FakeAuthRepository(db: appDb, player: sampleGuest),
        PlayerRepository(firestore),
      );
      await expectLater(
        guestRepo.share(pack.id, ['ezz']),
        throwsA(
          isA<PackException>().having(
            (e) => e.message,
            'message',
            'Create an account to share packs',
          ),
        ),
      );
      expect((await firestore.collection('shared_packs').get()).docs, isEmpty);
    });

    test('PK-08 importByCode saves once; a wrong code is rejected', () async {
      await addSharedPack('QA-ABCD', []);

      await repo.importByCode(' qa-abcd ');
      final imported = await repo.importByCode('QA-ABCD');

      final shared = await repo.sharedPacks();
      expect(shared, hasLength(1));
      expect(shared.single.isMine, isFalse);
      expect(shared.single.author, 'ezz');
      expect(shared.single.questionCount, 5);
      expect(await repo.myPacks(), isEmpty);
      expect((await repo.getQuestions(imported.id)).first.category, 'Sports');

      await expectLater(
        repo.importByCode('QA-ZZZZ'),
        throwsA(
          isA<PackException>().having(
            (e) => e.message,
            'message',
            'No pack with this code',
          ),
        ),
      );
    });

    test('PK-09 refreshShared pulls only packs shared with me', () async {
      await addSharedPack('QA-AAAA', ['u1', 'u3']);
      await addSharedPack('QA-BBBB', ['u3']);

      await repo.refreshShared();

      final shared = await repo.sharedPacks();
      expect(shared.map((p) => p.shareCode), ['QA-AAAA']);

      // A pack I shared with myself stays only in "My packs".
      await firestore.collection('shared_packs').doc('QA-MINE').set({
        ...(await firestore.collection('shared_packs').doc('QA-AAAA').get())
            .data()!,
        'authorId': 'u1',
      });
      await repo.refreshShared();
      expect((await repo.sharedPacks()).map((p) => p.shareCode), ['QA-AAAA']);
      await expectLater(
        repo.importByCode('QA-MINE'),
        throwsA(
          isA<PackException>().having(
            (e) => e.message,
            'message',
            'This is your own pack',
          ),
        ),
      );
    });
  });
}
