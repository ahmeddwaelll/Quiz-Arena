import '../../game/models/game_config.dart';

class MatchSummary {
  const MatchSummary({
    required this.mode,
    required this.category,
    required this.date,
    required this.score,
    required this.correctCount,
    required this.questionCount,
  });

  final GameMode mode;
  final String category;
  final DateTime date;
  final int score;
  final int correctCount;
  final int questionCount;
}
