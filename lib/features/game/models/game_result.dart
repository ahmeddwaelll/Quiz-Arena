import 'game_config.dart';
import 'question.dart';

class AnswerRecord {
  const AnswerRecord({
    required this.question,
    required this.chosenIndex,
    required this.timeTaken,
    this.skipped = false,
    this.playerName,
  });

  final Question question;
  final int? chosenIndex;
  final Duration timeTaken;
  final bool skipped;
  final String? playerName;

  bool get isCorrect => chosenIndex == question.correctIndex;
}

class GameResult {
  const GameResult({
    required this.id,
    required this.playedAt,
    required this.config,
    required this.answers,
    required this.scores,
  });

  final String id;
  final DateTime playedAt;
  final GameConfig config;
  final List<AnswerRecord> answers;
  final Map<String, int> scores;

  int get correctCount => answers.where((a) => a.isCorrect).length;

  double get accuracy => answers.isEmpty ? 0 : correctCount / answers.length;

  Duration get totalTime =>
      answers.fold(Duration.zero, (sum, a) => sum + a.timeTaken);

  int get bestStreak {
    var best = 0;
    var current = 0;
    for (final answer in answers) {
      if (answer.isCorrect) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }

  List<AnswerRecord> answersFor(String player) =>
      answers.where((a) => a.playerName == player).toList();

  GameResult forPlayer(String player) => GameResult(
        id: id,
        playedAt: playedAt,
        config: config,
        answers: answersFor(player),
        scores: {player: scores[player] ?? 0},
      );
}
