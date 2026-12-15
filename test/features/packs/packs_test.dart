import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/core/router/app_routes.dart';
import 'package:quiz_arena/core/sync/connectivity_service.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/packs/repositories/pack_repository.dart';
import 'package:quiz_arena/features/packs/viewmodels/pack_editor_view_model.dart';
import 'package:quiz_arena/features/packs/viewmodels/packs_view_model.dart';
import 'package:quiz_arena/features/packs/views/pack_editor_page.dart';
import 'package:quiz_arena/features/packs/views/packs_page.dart';
import 'package:quiz_arena/features/packs/views/widgets/pack_card.dart';

import '../../helpers/fake_firebase.dart';
import '../../helpers/fakes.dart';
import '../../helpers/pump_page.dart';
import '../../helpers/sample_data.dart';
import '../../helpers/test_database.dart';

void main() {
  late FakePackRepository packs;
  late FakeConnectivity network;

  setUp(() {
    network = FakeConnectivity()..current = [ConnectivityResult.wifi];
    packs = FakePackRepository([
      samplePack(id: 'p1', name: 'Space Facts', questionCount: 5),
      samplePack(id: 'p2', name: 'Tiny Pack', questionCount: 4),
      samplePack(id: 's1', name: 'Football Legends', isMine: false),
    ]);
  });

  List<Provider> providers({bool guest = false}) => [
    Provider<ConnectivityService>.value(value: ConnectivityService(network)),
    Provider<PackRepository>.value(value: packs),
    Provider<AuthRepository>.value(
      value: FakeAuthRepository(
        db: unusedDatabase,
        player: guest ? sampleGuest : samplePlayer,
      ),
    ),
  ];

  group('PacksViewModel', () {
    test(
      'PK-10 delete then undo puts the pack and its questions back',
      () async {
        final appDb = await openTestDatabase();
        addTearDown(appDb.close);
        final firestore = FakeFirebaseFirestore();
        final repo = PackRepository(
          appDb,
          firestore,
          FakeAuthRepository(db: appDb),
          PlayerRepository(firestore),
        );
        final saved = await repo.savePack(
          samplePack(id: ''),
          sampleQuestions(5),
        );
        final vm = PacksViewModel(repo);
        await vm.load();

        await vm.deletePack(vm.myPacks.single);
        expect(vm.myPacks, isEmpty);
        expect(await repo.getQuestions(saved.id), isEmpty);

        await vm.undoDelete();
        expect(vm.myPacks.single.id, saved.id);
        expect(vm.myPacks.single.questionCount, 5);
        expect(
          (await repo.getQuestions(saved.id)).map((q) => q.text),
          sampleQuestions(5).map((q) => q.text),
        );
      },
    );

    test('PK-12 a wrong share code gives a message', () async {
      final vm = PacksViewModel(packs);
      expect(await vm.importByCode('QA-ZZZZ'), 'No pack with this code');
    });
  });

  group('DraftQuestion.isComplete', () {
    DraftQuestion q(List<String> options, int? correct) => DraftQuestion(
      id: 0,
      text: 'Q?',
      options: options,
      correctIndex: correct,
    );

    test('PK-12 needs text, four different options and a correct answer', () {
      expect(q(['a', 'b', 'c', 'd'], 0).isComplete, isTrue);
      expect(q(['a', 'b', 'c', 'd'], null).isComplete, isFalse);
      expect(q(['a', 'b', 'c', ' '], 0).isComplete, isFalse);
      expect(q(['a', 'B', 'c', 'b'], 0).isComplete, isFalse); // duplicate
      expect(
        DraftQuestion(
          id: 0,
          options: ['a', 'b', 'c', 'd'],
          correctIndex: 0,
        ).isComplete,
        isFalse,
      ); // no text
    });
  });

  group('PackEditorViewModel', () {
    test('PK-12 removing a question keeps the selection on it', () {
      final vm = PackEditorViewModel(packs);
      vm.addQuestion();
      vm.addQuestion();
      vm.addQuestion(); // selected: 2
      final selected = vm.selectedQuestion;
      vm.removeQuestion(0);
      expect(vm.selectedQuestion, same(selected));
      expect(vm.hasUnsavedChanges, isTrue);
    });

    test('PK-12 save needs a name and complete questions', () async {
      final vm = PackEditorViewModel(packs);
      expect(await vm.save(), isFalse);
      expect(vm.error, 'Give the pack a name');

      vm.setName('Quiz night');
      vm.addQuestion(); // empty question
      expect(await vm.save(), isFalse);
      expect(vm.error, contains('Question 1'));

      vm.setQuestionText(0, 'Capital of Egypt?');
      for (final (i, option) in ['Cairo', 'Giza', 'Luxor', 'Aswan'].indexed) {
        vm.setOption(0, i, option);
      }
      vm.setCorrect(0, 0);
      expect(await vm.save(), isTrue);
      expect(vm.hasUnsavedChanges, isFalse);
      expect(packs.packs.last.name, 'Quiz night');
      expect(
        packs.questions[packs.packs.last.id]!.single.text,
        'Capital of Egypt?',
      );
    });

    test('PK-12 editing loads the saved questions', () async {
      final vm = PackEditorViewModel(packs, packs.packs.first);
      await vm.load();
      expect(vm.isEditing, isTrue);
      expect(vm.questions, hasLength(5));
      expect(vm.questions.first.text, 'Question 0');
    });
  });

  for (final size in [phoneSize, wideSize]) {
    final label = size == phoneSize ? 'phone' : 'wide';

    testWidgets('PK-12 Packs page shows packs and tabs ($label)', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const PacksPage(),
        size: size,
        providers: providers(),
      );
      expect(find.text('Space Facts'), findsOneWidget);
      expect(find.text('New pack'), findsOneWidget);

      await tester.tap(find.text('Shared with me'));
      await tester.pumpAndSettle();
      expect(find.text('Football Legends'), findsOneWidget);
      expect(find.text('Enter share code'), findsOneWidget);
    });

    testWidgets('PK-12 Pack editor adds and fills a question ($label)', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const PackEditorPage(),
        size: size,
        providers: providers(),
      );
      expect(find.text('New pack'), findsOneWidget);
      expect(find.text('Questions (0)'), findsOneWidget);

      await tester.tap(find.text('Add question').first);
      await tester.pumpAndSettle();
      expect(find.text('Questions (1)'), findsOneWidget);
      expect(find.text('Option A'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Question text'),
        'Capital of Egypt?',
      );
      await tester.pumpAndSettle();
      expect(find.text('Capital of Egypt?'), findsWidgets);
    });
  }

  testWidgets('PK-12 Packs page builds in the dark theme', (tester) async {
    await pumpPage(
      tester,
      const PacksPage(),
      size: wideSize,
      theme: AppTheme.dark,
      providers: providers(),
    );
    expect(find.text('Space Facts'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PK-12 a load error shows Try again', (tester) async {
    packs.error = Exception('disk full');
    await pumpPage(tester, const PacksPage(), providers: providers());
    expect(find.text('Something went wrong'), findsOneWidget);

    packs.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Space Facts'), findsOneWidget);
  });

  testWidgets('PK-12 offline, Shared shows the saved packs and a note', (
    tester,
  ) async {
    network.current = [ConnectivityResult.none];
    await pumpPage(tester, const PacksPage(), providers: providers());
    await tester.tap(find.text('Shared with me'));
    await tester.pumpAndSettle();
    expect(find.text('Football Legends'), findsOneWidget);
    expect(find.textContaining("You're offline"), findsOneWidget);
  });

  testWidgets('PK-12 guests have no Share in the pack menu', (tester) async {
    await pumpPage(
      tester,
      const PacksPage(),
      providers: providers(guest: true),
    );
    await tester.tap(find.byTooltip('Pack options').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Share'), findsNothing);
  });

  testWidgets('PK-12 Pack editor loads an existing pack', (tester) async {
    await pumpPage(
      tester,
      PackEditorPage(pack: packs.packs.first),
      size: wideSize,
      providers: providers(),
    );
    expect(find.text('Edit pack'), findsOneWidget);
    expect(find.text('Questions (5)'), findsOneWidget);
  });

  testWidgets('PK-12 typed pack name survives switching layout', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const PackEditorPage(),
      size: phoneSize,
      providers: providers(),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Rotation Pack',
    );
    tester.view.physicalSize = wideSize; // "rotate"
    await tester.pumpAndSettle();
    expect(find.text('Rotation Pack'), findsOneWidget);
  });

  testWidgets('PK-11 Play needs 5 questions and opens the game', (
    tester,
  ) async {
    GameConfig? started;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const PacksPage()),
        GoRoute(
          path: AppRoutes.question,
          builder: (_, state) {
            started = state.extra as GameConfig;
            return const Scaffold(body: Text('Question page'));
          },
        ),
      ],
    );
    tester.view.physicalSize = phoneSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: providers(),
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    Finder playOf(String name) => find.descendant(
      of: find.widgetWithText(PackCard, name),
      matching: find.widgetWithText(FilledButton, 'Play'),
    );

    // 4 questions: disabled, with a hint.
    expect(tester.widget<FilledButton>(playOf('Tiny Pack')).onPressed, isNull);
    expect(find.text('Add at least 5 questions to play'), findsOneWidget);

    // 5 questions: straight to the Question page with the pack.
    await tester.tap(playOf('Space Facts'));
    await tester.pumpAndSettle();
    expect(find.text('Question page'), findsOneWidget);
    expect(started!.mode, GameMode.customPack);
    expect(started!.packId, 'p1');
    expect(started!.questionCount, 5);
  });
}
