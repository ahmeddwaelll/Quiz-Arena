import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/constants/app_strings.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/core/widgets/app_logo.dart';
import 'package:quiz_arena/core/widgets/empty_state.dart';
import 'package:quiz_arena/core/widgets/section_header.dart';
import 'package:quiz_arena/core/widgets/voice_command_button.dart';

/// Starter tests for the shared widgets in lib/core/widgets/.
///
/// Pattern for page tests: wrap the widget in a MaterialApp with the real
/// theme (widgets read colours and spacing from it), then check what's shown.
Widget wrap(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('WID-01 AppLogo shows the app name', (tester) async {
    await tester.pumpWidget(wrap(const AppLogo()));
    expect(find.text(AppStrings.appName), findsOneWidget);

    await tester.pumpWidget(wrap(const AppLogo(showName: false)));
    expect(find.text(AppStrings.appName), findsNothing);
  });

  testWidgets('WID-02 VoiceCommandButton shows a coming-soon message', (tester) async {
    await tester.pumpWidget(wrap(const VoiceCommandButton()));
    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pump();
    expect(find.text('Voice commands coming soon'), findsOneWidget);
  });

  testWidgets('WID-03 EmptyState shows the button only with an action', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      wrap(
        EmptyState(
          icon: Icons.inbox_rounded,
          title: 'Nothing here',
          message: 'Add something',
          actionLabel: 'Add',
          onAction: () => tapped = true,
        ),
      ),
    );
    expect(find.text('Nothing here'), findsOneWidget);
    await tester.tap(find.text('Add'));
    expect(tapped, isTrue);

    await tester.pumpWidget(
      wrap(
        const EmptyState(
          icon: Icons.inbox_rounded,
          title: 'Nothing here',
          message: 'Add something',
        ),
      ),
    );
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('WID-04 SectionHeader shows its title and optional action', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        SectionHeader(title: 'Recent', actionLabel: 'See all', onAction: () {}),
      ),
    );
    expect(find.text('Recent'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);
  });

  testWidgets('WID-05 shared widgets build in the dark theme', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            AppLogo(),
            SectionHeader(title: 'Dark'),
          ],
        ),
        theme: AppTheme.dark,
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
