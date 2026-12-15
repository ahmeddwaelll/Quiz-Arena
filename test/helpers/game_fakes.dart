import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/models/game_result.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';
import 'package:quiz_arena/features/game/repositories/question_repository.dart';

import 'sample_data.dart';

/// Waits 1 s, then gives 'Question 0', 'Question 1', ... (or throws [error]).
class FakeQuestionRepository implements QuestionRepository {
  FakeQuestionRepository({this.error});

  final Exception? error;

  @override
  Future<List<Question>> loadQuestions(GameConfig config) async {
    await Future.delayed(const Duration(seconds: 1));
    if (error != null) throw error!;
    return sampleQuestions(config.questionCount);
  }
}

/// Keeps every saved game in [saved] instead of writing to SQLite.
class FakeMatchRepository implements MatchRepository {
  final List<GameResult> saved = [];

  @override
  Future<void> save(GameResult result) async => saved.add(result);

  @override
  Future<List<Question>> getQuestions(String matchId) async => [];
}
