import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/models/game_result.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/game/views/results_page.dart';

import '../../../helpers/fakes.dart';

void main() {
  testWidgets('RP-01 an answered challenge, 245 vs 210: You win!', (
    tester,
  ) async {
    final result = GameResult(
      id: 'm1',
      playedAt: DateTime(2026, 12, 15),
      config: const GameConfig(
        mode: GameMode.challenge,
        challengeId: 'c1',
        opponentName: 'Ezz',
        opponentScore: 210,
      ),
      answers: const [
        AnswerRecord(
          question: Question(
            text: 'Question 1',
            options: ['A', 'B', 'C', 'D'],
            correctIndex: 0,
            category: 'History',
            difficulty: 'easy',
          ),
          chosenIndex: 0,
          timeTaken: Duration(seconds: 5),
        ),
      ],
      scores: const {'You': 245},
    );

    await tester.pumpWidget(
      // The page reads the signed-in player; the database is never opened.
      Provider<AuthRepository>.value(
        value: FakeAuthRepository(db: AppDatabase()),
        child: MaterialApp(
          theme: AppTheme.light,
          home: ResultsPage(result: result),
        ),
      ),
    );

    expect(find.text('You 245  vs  Ezz 210'), findsOneWidget);
    expect(find.text('You win!'), findsOneWidget);
  });
}
