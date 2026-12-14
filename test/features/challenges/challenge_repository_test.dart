import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
import 'package:quiz_arena/features/game/models/question.dart';

final _sara = Player(
  id: 'a',
  nickname: 'Sara',
  email: 'sara@test.com',
  isGuest: false,
  createdAt: DateTime(2026, 12, 1),
);

final _questions = [
  for (var i = 0; i < 3; i++)
    Question(
      text: 'Question $i',
      options: ['A', 'B', 'C', 'D'],
      correctIndex: i,
      category: 'History',
      difficulty: 'easy',
    ),
];

void main() {
  late FakeFirebaseFirestore firestore;
  late ChallengeRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = ChallengeRepository(firestore);
  });

  Future<void> createChallenge(String id, {String toId = 'b'}) {
    return repository.create(
      id: id,
      from: _sara,
      toId: toId,
      toNickname: 'Omar',
      category: 'History',
      difficulty: 'easy',
      questions: _questions,
      fromScore: 210,
    );
  }

  Future<Map<String, dynamic>> challengeDoc(String id) async =>
      (await firestore.collection('challenges').doc(id).get()).data()!;

  test(
    'CHL-04 create twice with the same id keeps the friend\'s score',
    () async {
      await createChallenge('m1');
      await repository.submitAttempt(
        challengeId: 'm1',
        uid: 'b',
        matchId: 'm2',
        score: 180,
      );

      await createChallenge('m1'); // retry of the same upload

      final docs = await firestore.collection('challenges').get();
      expect(docs.size, 1);
      expect((await challengeDoc('m1'))['toScore'], 180);
      expect(await repository.getQuestions('m1'), hasLength(_questions.length));
    },
  );

  test('CHL-05 first submitAttempt counts', () async {
    await createChallenge('m1');

    final counted = await repository.submitAttempt(
      challengeId: 'm1',
      uid: 'b',
      matchId: 'm2',
      score: 180,
    );

    expect(counted, isTrue);
    final attempt = await firestore.doc('challenges/m1/attempts/b').get();
    expect(attempt.data()!['matchId'], 'm2');
    expect(attempt.data()!['score'], 180);
    expect((await challengeDoc('m1'))['toScore'], 180);
  });

  test('CHL-06 a second attempt with another match does not count', () async {
    await createChallenge('m1');
    await repository.submitAttempt(
      challengeId: 'm1',
      uid: 'b',
      matchId: 'm2',
      score: 180,
    );

    final counted = await repository.submitAttempt(
      challengeId: 'm1',
      uid: 'b',
      matchId: 'm3',
      score: 300,
    );

    expect(counted, isFalse);
    expect((await challengeDoc('m1'))['toScore'], 180);
  });

  test(
    'CHL-07 retrying the same match returns true and changes nothing',
    () async {
      await createChallenge('m1');
      await repository.submitAttempt(
        challengeId: 'm1',
        uid: 'b',
        matchId: 'm2',
        score: 180,
      );

      final counted = await repository.submitAttempt(
        challengeId: 'm1',
        uid: 'b',
        matchId: 'm2',
        score: 180,
      );

      expect(counted, isTrue);
      expect((await challengeDoc('m1'))['toScore'], 180);
    },
  );

  test(
    'CHL-08 received and sent return the right challenges, newest first',
    () async {
      Future<void> add(String id, String fromId, String toId, int day) {
        return firestore.collection('challenges').doc(id).set({
          'fromId': fromId,
          'fromNickname': fromId,
          'toId': toId,
          'toNickname': toId,
          'category': 'History',
          'difficulty': 'easy',
          'questions': _questions.map((q) => q.toMap()).toList(),
          'fromScore': 100,
          'toScore': null,
          'createdAt': Timestamp.fromDate(DateTime(2026, 12, day)),
        });
      }

      await add('old', 'a', 'b', 1);
      await add('new', 'a', 'b', 5);
      await add('other', 'c', 'a', 3);

      final received = await repository.received('b');
      expect(received.map((c) => c.id), ['new', 'old']);

      final sent = await repository.sent('a');
      expect(sent.map((c) => c.id), ['new', 'old']);

      final receivedByA = await repository.received('a');
      expect(receivedByA.map((c) => c.id), ['other']);
    },
  );
}
