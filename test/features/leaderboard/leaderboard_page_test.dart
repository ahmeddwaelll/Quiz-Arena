import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/core/utils/ids.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/leaderboard/repositories/leaderboard_repository.dart';
import 'package:quiz_arena/features/leaderboard/viewmodels/leaderboard_view_model.dart';
import 'package:quiz_arena/features/leaderboard/models/leaderboard_entry.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/leaderboard/views/leaderboard_page.dart';

import '../../helpers/fake_firebase.dart';
import '../../helpers/fakes.dart';
import '../../helpers/sample_data.dart';

class _RetryBoard extends LeaderboardRepository {
  _RetryBoard(super.firestore);
  bool offline = true;
  @override
  Future<List<LeaderboardEntry>> topGlobal({int limit = 20}) async {
    if (offline) throw Exception('offline');
    return super.topGlobal(limit: limit);
  }
}

void main() {
  test('LB-08 refresh recovers without losing the other tab', () async {
    final repo = _RetryBoard(FakeFirebaseFirestore());
    final vm = LeaderboardViewModel(repo, sampleGuest);
    addTearDown(vm.dispose);
    await vm.load();
    expect(vm.failed, isTrue);
    vm.selectTab(LeaderboardTab.weekly);
    expect(vm.failed, isFalse);
    expect(vm.entries, isEmpty);
    vm.selectTab(LeaderboardTab.global);
    repo.offline = false;
    await vm.refresh();
    expect(vm.failed, isFalse);
    expect(vm.currentUserEntry, isNull);
  });
  testWidgets('LB-09 keeps the weekly tab and current rank after rotation', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = FakeFirebaseFirestore();
    final week = weekIdFor(DateTime.now());
    for (var i = 1; i <= 27; i++) {
      final data = {'nickname': 'Player $i', 'gamesPlayed': i};
      await store.doc('leaderboard_global/u$i').set({...data, 'totalScore': i});
      if (i <= 8) {
        await store.doc('leaderboard_weekly/$week/entries/u$i').set({
          ...data,
          'bestScore': i,
        });
      }
    }
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AuthRepository>.value(
            value: FakeAuthRepository(db: unusedDatabase),
          ),
          Provider.value(value: LeaderboardRepository(store)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          home: const LeaderboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rankCard = find.byKey(const ValueKey('your-rank'));
    expect(
      find.descendant(of: rankCard, matching: find.text('#27')),
      findsOneWidget,
    );
    expect(find.textContaining('Resets'), findsNothing);

    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Resets'), findsOneWidget);
    expect(
      find.descendant(of: rankCard, matching: find.text('#8')),
      findsOneWidget,
    );

    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.textContaining('Resets'), findsOneWidget);
    expect(
      find.descendant(of: rankCard, matching: find.text('#8')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
