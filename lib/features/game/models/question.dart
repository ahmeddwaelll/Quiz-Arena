import 'dart:convert';
import 'dart:math';

class Question {
  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.category,
    required this.difficulty,
  });

  final String text;
  final List<String> options;
  final int correctIndex;
  final String category;
  final String difficulty;

  // One question from the API, requested with encode=url3986.
  // [random] is only passed by tests, to get a known order.
  factory Question.fromApiJson(Map<String, dynamic> json, {Random? random}) {
    final correct = Uri.decodeComponent(json['correct_answer']);
    final wrong = (json['incorrect_answers'] as List)
        .map((answer) => Uri.decodeComponent(answer))
        .toList();

    final options = [...wrong, correct];
    options.shuffle(random ?? Random());

    return Question(
      text: Uri.decodeComponent(json['question']),
      options: options,
      correctIndex: options.indexOf(correct),
      category: Uri.decodeComponent(json['category']),
      difficulty: Uri.decodeComponent(json['difficulty']),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'text': text,
      'options': options,
      'correctIndex': correctIndex,
      'category': category,
      'difficulty': difficulty,
    };
  }

  factory Question.fromMap(Map<String, Object?> map) {
    var options = map['options'];
    if (options is String) {
      options = jsonDecode(options);
    }

    return Question(
      text: map['text'] as String,
      options: List<String>.from(options as List),
      correctIndex: map['correctIndex'] as int,
      category: map['category'] as String,
      difficulty: map['difficulty'] as String,
    );
  }
}
