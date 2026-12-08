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
}
