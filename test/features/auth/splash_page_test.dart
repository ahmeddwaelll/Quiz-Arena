import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/core/router/app_routes.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/auth/views/splash_page.dart';

class _FakeAuth extends Fake implements AuthRepository {
  _FakeAuth(this.player);
  final Player? player;

  @override
  Future<Player?> restoreSession() async => player;
}

Future<void> _pumpSplash(WidgetTester tester, Player? player) async {
  final router = GoRouter(
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.home, builder: (_, _) => const Text('Home')),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const Text('Login')),
    ],
  );
  await tester.pumpWidget(
    Provider<AuthRepository>.value(
      value: _FakeAuth(player),
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  // The splash waits 2 s for its animation, then navigates.
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('SPL-01 signed in goes to Home', (tester) async {
    await _pumpSplash(
      tester,
      Player(
        id: 'u1',
        nickname: 'Sara',
        isGuest: false,
        createdAt: DateTime(2026),
      ),
    );
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('SPL-01 signed out goes to Login', (tester) async {
    await _pumpSplash(tester, null);
    expect(find.text('Login'), findsOneWidget);
  });
}
