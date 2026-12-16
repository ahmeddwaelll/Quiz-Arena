import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:quiz_arena/core/network/api_exception.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';
import 'package:quiz_arena/features/game/models/category.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/repositories/category_repository.dart';
import 'package:quiz_arena/features/game/views/game_setup_page.dart';

import '../../../helpers/category_fakes.dart';
import '../../../helpers/fake_firebase.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/pump_page.dart';
import '../../../helpers/sample_data.dart';

List<SingleChildWidget> setupProviders(
    FakeCategoryRepository categories, {
      Player? player,
    }) => [
  Provider<CategoryRepository>.value(value: categories),
  Provider<PlayerRepository>.value(
    value: PlayerRepository(FakeFirebaseFirestore()),
  ),
  Provider<AuthRepository>.value(
    value: FakeAuthRepository(db: unusedDatabase, player: player),
  ),
];

void main() {
  testWidgets('SET-01 shows a spinner, then the API categories', (tester) async {
    tester.view.physicalSize = phoneSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final completer = Completer<List<Category>>();
    final categories = FakeCategoryRepository()..pending = completer.future;

    await tester.pumpWidget(
      MultiProvider(
        providers: setupProviders(categories),
        child: MaterialApp(theme: AppTheme.light, home: const GameSetupPage()),
      ),
    );
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Any category'), findsOneWidget);
    expect(find.text('General Knowledge'), findsNothing);

    completer.complete(const [
      Category(id: 9, name: 'General Knowledge'),
      Category(id: 17, name: 'Science & Nature'),
    ]);
    await tester.pumpAndSettle();

    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'General Knowledge'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Science & Nature'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Any category'), findsOneWidget);
  });

  testWidgets('SET-02 a category error shows a message and Retry works', (
      tester,
      ) async {
    final categories = FakeCategoryRepository(
      error: ApiException.of(ApiErrorType.noInternet),
    );

    await pumpPage(
      tester,
      const GameSetupPage(),
      providers: setupProviders(categories),
    );

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.ensureVisible(find.text('Hard'));
    await tester.tap(find.text('Hard'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Any category · Hard'), findsOneWidget);

    categories
      ..error = null
      ..categories = const [Category(id: 9, name: 'General Knowledge')];
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'General Knowledge'), findsOneWidget);
  });

  testWidgets('SET-08 a guest in Challenge sees the lock and cannot start', (
      tester,
      ) async {
    await pumpPage(
      tester,
      const GameSetupPage(initialMode: GameMode.challenge),
      providers: setupProviders(FakeCategoryRepository(), player: sampleGuest),
    );

    expect(find.text('Create an account to challenge friends'), findsOneWidget);
    expect(find.text("Friend's nickname"), findsNothing);

    final start = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Start game'),
        matching: find.bySubtype<FilledButton>(),
      ),
    );
    expect(start.onPressed, isNull);
  });
}