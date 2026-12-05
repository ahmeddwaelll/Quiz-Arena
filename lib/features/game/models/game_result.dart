import 'game_config.dart';
import 'question.dart';

/// What happened on one question. Shown as a card in the Results review list.
class AnswerRecord {
  const AnswerRecord({
    required this.question,
    required this.chosenIndex,
    required this.timeTaken,
    this.skipped = false,
    this.playerName,
  });

  /// The whole question, so the review card has its text, options,
  /// correct answer and category.
  final Question question;

  /// The option the player picked (0–3), or null if they skipped
  /// or the time ran out.
  final int? chosenIndex;

  /// How long the player took on this question.
  final Duration timeTaken;

  /// True if the Skip lifeline was used. Lets Results tell
  /// "Skipped" (true) apart from "Time's up" (false, with no chosen option).
  final bool skipped;

  /// Who answered, in Pass & Play. Null in the other modes.
  final String? playerName;

  /// Calculated, not stored. A null chosenIndex never equals the
  /// correct index, so skipped and timed-out answers count as not correct.
  bool get isCorrect => chosenIndex == question.correctIndex;
}

/// The outcome of a whole game, passed from the Question page to Results.
class GameResult {
  const GameResult({
    required this.config,
    required this.answers,
    required this.scores,
  });

  /// The settings the game was played with (mode, category, players…).
  final GameConfig config;

  /// One record per question, in the order they were played.
  final List<AnswerRecord> answers;

  /// Player name → final score. Solo uses a single entry, e.g. {'You': 820}.
  final Map<String, int> scores;

  // Summary stats. They are getters (calculated from [answers] every time
  // they are read), so they can never disagree with the answers.

  /// How many answers were correct.
  int get correctCount => answers.where((a) => a.isCorrect).length;

  /// Share of correct answers, from 0.0 to 1.0 (0.7 = 70%).
  /// Returns 0 when there are no answers, to avoid dividing by zero.
  double get accuracy => answers.isEmpty ? 0 : correctCount / answers.length;

  /// All the time spent, added up.
  Duration get totalTime =>
      answers.fold(Duration.zero, (sum, a) => sum + a.timeTaken);

  /// The longest run of correct answers in a row.
  int get bestStreak {
    var best = 0;
    var current = 0;
    for (final answer in answers) {
      if (answer.isCorrect) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0; // a wrong, skipped or timed-out answer breaks the run
      }
    }
    return best;
  }

  // Pass & Play: per-player view.

  /// Only the answers given by [player].
  List<AnswerRecord> answersFor(String player) =>
      answers.where((a) => a.playerName == player).toList();

  /// A smaller result with only [player]'s answers and score, so all the
  /// getters above work per player, e.g. `result.forPlayer('Sara').accuracy`.
  GameResult forPlayer(String player) => GameResult(
        config: config,
        answers: answersFor(player),
        scores: {player: scores[player] ?? 0},
      );
}
