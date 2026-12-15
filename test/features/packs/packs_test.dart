import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/features/packs/models/question_pack.dart';
import 'package:quiz_arena/features/packs/viewmodels/pack_editor_view_model.dart';
import 'package:quiz_arena/features/packs/viewmodels/packs_view_model.dart';
import 'package:quiz_arena/features/packs/views/pack_editor_page.dart';
import 'package:quiz_arena/features/packs/views/packs_page.dart';

import '../../helpers/pump_page.dart';

void main() {
  group('PacksViewModel', () {
    test('delete then undo puts the pack back in place', () {
      final vm = PacksViewModel();
      final second = vm.myPacks[1];
      vm.deletePack(second);
      expect(vm.myPacks, isNot(contains(second)));
      vm.undoDelete();
      expect(vm.myPacks[1], second);
    });

    test('import adds a shared pack, but not for an empty code', () {
      final vm = PacksViewModel();
      final before = vm.sharedPacks.length;
      expect(vm.importByCode('  '), isFalse);
      expect(vm.importByCode('qa-7f3k'), isTrue);
      expect(vm.sharedPacks.length, before + 1);
      expect(vm.sharedPacks.first.name, 'Pack QA-7F3K');
    });
  });

  group('DraftQuestion.isComplete', () {
    DraftQuestion q(List<String> options, int? correct) => DraftQuestion(
      id: 0,
      text: 'Q?',
      options: options,
      correctIndex: correct,
    );

    test('needs text, four different options and a correct answer', () {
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
    test('removing a question keeps the selection on the same question', () {
      final vm = PackEditorViewModel();
      vm.addQuestion();
      vm.addQuestion();
      vm.addQuestion(); // selected: 2
      final selected = vm.selectedQuestion;
      vm.removeQuestion(0);
      expect(vm.selectedQuestion, same(selected));
      expect(vm.hasUnsavedChanges, isTrue);
      vm.save();
      expect(vm.hasUnsavedChanges, isFalse);
    });
  });

  for (final size in [phoneSize, wideSize]) {
    final label = size == phoneSize ? 'phone' : 'wide';

    testWidgets('Packs page shows packs and tabs ($label)', (tester) async {
      await pumpPage(tester, const PacksPage(), size: size);
      expect(find.text('My Movie Pack'), findsOneWidget);
      expect(find.text('New pack'), findsOneWidget);

      await tester.tap(find.text('Shared with me'));
      await tester.pumpAndSettle();
      expect(find.text('Football Legends'), findsOneWidget);
      expect(find.text('Enter share code'), findsOneWidget);
    });

    testWidgets('Pack editor adds and fills a question ($label)', (
      tester,
    ) async {
      await pumpPage(tester, const PackEditorPage(), size: size);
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

  testWidgets('Packs page builds in the dark theme', (tester) async {
    await pumpPage(
      tester,
      const PacksPage(),
      size: wideSize,
      theme: AppTheme.dark,
    );
    expect(find.text('My Movie Pack'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pack editor opens an existing pack in edit mode', (
    tester,
  ) async {
    final pack = QuestionPack(
      id: 'x',
      name: 'Test Pack',
      description: 'd',
      category: 'History',
      questionCount: 2,
      authorId: 'me',
      author: 'You',
      isMine: true,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    );
    await pumpPage(tester, PackEditorPage(pack: pack), size: wideSize);
    expect(find.text('Edit pack'), findsOneWidget);
    expect(find.text('Questions (2)'), findsOneWidget);
  });

  testWidgets('typed pack name survives switching layout', (tester) async {
    await pumpPage(tester, const PackEditorPage(), size: phoneSize);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Rotation Pack',
    );
    tester.view.physicalSize = wideSize; // "rotate"
    await tester.pumpAndSettle();
    expect(find.text('Rotation Pack'), findsOneWidget);
  });
}
