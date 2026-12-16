import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_arena/core/router/app_routes.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/profile/views/profile_page.dart';

import 'profile_fixtures.dart';

void main() {
  testWidgets('PRO-05 challenge chips, retry, empty tabs and guest access', (
    tester,
  ) async {
    final invites = Invitations();
    final network = Network()..online = false;
    Widget page({bool guest = false}) => withProfile(
      MaterialApp(theme: AppTheme.light, home: const ProfilePage()),
      guest: guest,
      invitations: invites,
      network: network,
    );
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.text('Connect to see your challenges'), findsOneWidget);
    network.online = true;
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    await tester.ensureVisible(find.text('Sent'));
    await tester.tap(find.text('Sent'));
    await tester.pumpAndSettle();
    expect(find.text('Waiting'), findsOneWidget);
    expect(find.text('You won'), findsOneWidget);
    expect(find.text('Play'), findsNothing);
    invites.empty = true;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page());
    await tester.pumpAndSettle();
    expect(find.text('No received challenges'), findsOneWidget);
    await tester.ensureVisible(find.text('Sent'));
    await tester.tap(find.text('Sent'));
    await tester.pumpAndSettle();
    expect(find.text('No sent challenges'), findsOneWidget);
    await tester.pumpWidget(page(guest: true));
    await tester.pumpAndSettle();
    expect(find.text('Create an account to challenge friends'), findsOneWidget);
    expect(find.text('Play'), findsNothing);
  });
  testWidgets('PRO-06 Play passes the received challenge to Question', (
    tester,
  ) async {
    GameConfig? config;
    final router = GoRouter(
      initialLocation: AppRoutes.profile,
      routes: [
        GoRoute(
          path: AppRoutes.profile,
          builder: (_, _) => const ProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.question,
          builder: (_, state) {
            config = state.extra as GameConfig;
            return const Scaffold();
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      withProfile(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Play'));
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(config?.mode, GameMode.challenge);
    expect(config?.challengeId, 'new');
    expect(config?.opponentScore, 760);
    expect(config?.opponentId, 'u2');
    expect(config?.difficulty, 'easy');
    expect(config?.questionCount, 10);
  });
}
