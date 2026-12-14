import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/challenges/models/challenge.dart';
import 'package:quiz_arena/features/game/models/question.dart';

Challenge _challenge({int? toScore, int questionCount = 1}) => Challenge(
      id: 'm1',
      fromId: 'a',
      fromNickname: 'Sara',
      toId: 'b',
      toNickname: 'Omar',
      category: 'History',
      difficulty: 'easy',
      questions: [
        for (var i = 0; i < questionCount; i++)
          Question(
            text: 'Question $i',
            options: ['A$i', 'B$i', 'C$i', 'D$i'],
            correctIndex: i % 4,
            category: 'History',
            difficulty: 'easy',
          ),
      ],
      fromScore: 210,
      toScore: toScore,
      createdAt: DateTime(2026, 12, 14, 10, 30),
    );

void main() {
  test('CHL-01 toFirestore then fromFirestore keeps the challenge', () {
    final original = _challenge(toScore: 180, questionCount: 10);
    final copy = Challenge.fromFirestore('m1', original.toFirestore());

    expect(copy.id, 'm1');
    expect(copy.fromNickname, 'Sara');
    expect(copy.toNickname, 'Omar');
    expect(copy.fromScore, 210);
    expect(copy.toScore, 180);
    expect(copy.createdAt, original.createdAt);
    expect(copy.questionCount, 10);
    for (var i = 0; i < 10; i++) {
      expect(copy.questions[i].text, 'Question $i');
      expect(copy.questions[i].options, original.questions[i].options);
      expect(copy.questions[i].correctIndex, original.questions[i].correctIndex);
    }
  });

  test('CHL-02 compareScores gives win, loss, draw', () {
    expect(compareScores(245, 210), ChallengeOutcome.win);
    expect(compareScores(200, 210), ChallengeOutcome.loss);
    expect(compareScores(210, 210), ChallengeOutcome.draw);
  });

  test('CHL-03 statusFor from each side, before and after the friend plays',
      () {
    final notPlayed = _challenge();
    expect(notPlayed.isCompleted, isFalse);
    expect(notPlayed.statusFor('a'), ChallengeStatus.waiting);
    expect(notPlayed.statusFor('b'), ChallengeStatus.newChallenge);

    final friendWon = _challenge(toScore: 245);
    expect(friendWon.statusFor('a'), ChallengeStatus.lost);
    expect(friendWon.statusFor('b'), ChallengeStatus.won);

    final friendLost = _challenge(toScore: 200);
    expect(friendLost.statusFor('a'), ChallengeStatus.won);
    expect(friendLost.statusFor('b'), ChallengeStatus.lost);

    final tie = _challenge(toScore: 210);
    expect(tie.statusFor('a'), ChallengeStatus.draw);
    expect(tie.statusFor('b'), ChallengeStatus.draw);
  });
}
