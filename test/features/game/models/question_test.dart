import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/game/models/question.dart';

// One question as Open Trivia DB sends it with encode=url3986.
final Map<String, dynamic> apiJson = {
  'type': 'multiple',
  'difficulty': 'easy',
  'category': 'Science%3A%20Computers',
  'question': 'What%20does%20%22CPU%22%20stand%20for%3F',
  'correct_answer': 'Central%20Processing%20Unit',
  'incorrect_answers': [
    'Central%20Process%20Unit',
    'Computer%20Personal%20Unit',
    'Central%20Processor%20Unit',
  ],
};

void main() {
  test('Q-01 fromApiJson decodes every text', () {
    final question = Question.fromApiJson(apiJson);

    expect(question.text, 'What does "CPU" stand for?');
    expect(question.category, 'Science: Computers');
    expect(question.difficulty, 'easy');
    expect(
      question.options,
      containsAll([
        'Central Processing Unit',
        'Central Process Unit',
        'Computer Personal Unit',
        'Central Processor Unit',
      ]),
    );
  });

  test('Q-02 the correct answer is always at correctIndex', () {
    for (var seed = 0; seed < 5; seed++) {
      final question = Question.fromApiJson(apiJson, random: Random(seed));

      expect(question.options.length, 4);
      expect(
        question.options[question.correctIndex],
        'Central Processing Unit',
      );
    }
  });
}
