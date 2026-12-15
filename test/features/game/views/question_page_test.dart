import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/core/sync/sync_service.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';
import 'package:quiz_arena/features/game/repositories/question_repository.dart';
import 'package:quiz_arena/features/game/views/question_page.dart';
import 'package:quiz_arena/features/game/views/widgets/question_answer_option.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/game_fakes.dart';

const phone = Size(390, 844);
const wide = Size(844, 390);

void main() {
  // Opens a solo game at [size] and waits for the questions (1 s).
  Future<void> openGame(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<QuestionRepository>.value(value: FakeQuestionRepository()),
          Provider<MatchRepository>.value(value: FakeMatchRepository()),
          Provider<SyncService>.value(
            value: FakeSyncService(db: unusedDatabase),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const QuestionPage(config: GameConfig(mode: GameMode.solo)),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
  }

  // Closes the page, so the game's timer stops before the test ends.
  Future<void> closeGame(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  // Top-left corner of answer button [i] (A, B, C, D).
  Offset option(WidgetTester tester, int i) =>
      tester.getTopLeft(find.byType(AnswerOptionButton).at(i));

  testWidgets('QP-01 phone: 1 column; wide: 2x2 grid', (tester) async {
    await openGame(tester, phone);
    for (var i = 1; i < 4; i++) {
      expect(option(tester, i).dx, option(tester, 0).dx);
      expect(option(tester, i).dy, greaterThan(option(tester, i - 1).dy));
    }

    tester.view.physicalSize = wide;
    await tester.pump();
    // A B on the first row, C D on the second.
    expect(option(tester, 1).dy, option(tester, 0).dy);
    expect(option(tester, 1).dx, greaterThan(option(tester, 0).dx));
    expect(option(tester, 2).dx, option(tester, 0).dx);
    expect(option(tester, 2).dy, greaterThan(option(tester, 0).dy));

    await closeGame(tester);
  });

  testWidgets('QP-02 rotation keeps the question, score and seconds', (
    tester,
  ) async {
    await openGame(tester, phone);
    await tester.pump(const Duration(seconds: 3)); // 17 s left
    await tester.ensureVisible(find.text('A0'));
    await tester.tap(find.text('A0')); // right: 10 + 17 = 27 points
    await tester.pump();

    tester.view.physicalSize = wide;
    await tester.pump();

    expect(find.text('Question 0'), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);

    await closeGame(tester);
  });
}
