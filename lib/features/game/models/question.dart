/// One multiple-choice trivia question.
class Question {
  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.category,
    required this.difficulty,
  });

  /// The question itself, e.g. "What is the capital of France?".
  final String text;

  /// Always four answers, shown as A, B, C, D.
  final List<String> options;

  /// Position of the right answer in [options] (0 = A, 1 = B, 2 = C, 3 = D).
  final int correctIndex;

  /// Stored per question because "Any category" mixes categories in one game.
  final String category;

  /// 'easy', 'medium' or 'hard'. Stored per question for the same reason.
  final String difficulty;
}
