import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/game/models/category.dart';
import 'package:quiz_arena/features/game/repositories/category_repository.dart';
import 'package:quiz_arena/features/home/models/home_summary.dart';
import 'package:quiz_arena/features/home/repositories/home_repository.dart';
import 'package:quiz_arena/features/home/views/home_page.dart';

import '../../../helpers/category_fakes.dart';
import '../../../helpers/fakes.dart';
import '../../../helpers/pump_page.dart';

/// Throws until [fail] is set to false, then gives a 3-day streak.
class _FakeHomeRepository implements HomeRepository {
  bool fail = true;

  @override
  Future<HomeSummary> getSummary(DateTime now) async {
    if (fail) throw Exception('database error');
    return const HomeSummary(
      streakDays: 3,
      weekPlayed: [true, true, true, false, false, false, false],
    );
  }
}

void main() {
  testWidgets('HOME-06 shows an error with Retry, and Retry loads the data', (
      tester,
      ) async {
    final home = _FakeHomeRepository();

    await pumpPage(
      tester,
      const HomePage(),
      providers: [
        Provider<HomeRepository>.value(value: home),
        Provider<CategoryRepository>.value(
          value: FakeCategoryRepository(
            categories: const [Category(id: 9, name: 'General Knowledge')],
          ),
        ),
        Provider<AuthRepository>.value(
          value: FakeAuthRepository(db: unusedDatabase),
        ),
      ],
    );

    expect(find.text('Could not load your progress.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    home.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Could not load your progress.'), findsNothing);
    expect(find.text('Hi, sara 👋'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('General Knowledge'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}