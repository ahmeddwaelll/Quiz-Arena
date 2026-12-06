import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/leaderboard/views/leaderboard_page.dart';

void main() {
  testWidgets('keeps the weekly tab and current rank after rotation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const LeaderboardPage(),
      ),
    );
    final rankCard = find.byKey(const ValueKey('your-rank'));
    expect(
      find.descendant(of: rankCard, matching: find.text('#27')),
      findsOneWidget,
    );
    expect(find.text('Resets in 3 days'), findsNothing);

    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.text('Resets in 3 days'), findsOneWidget);
    expect(
      find.descendant(of: rankCard, matching: find.text('#8')),
      findsOneWidget,
    );

    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.text('Resets in 3 days'), findsOneWidget);
    expect(
      find.descendant(of: rankCard, matching: find.text('#8')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
