import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/network/api_exception.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';
import 'package:quiz_arena/features/game/models/category.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/viewmodels/game_setup_view_model.dart';

import '../../../helpers/category_fakes.dart';
import '../../../helpers/fake_firebase.dart';
import '../../../helpers/fakes.dart';

Future<GameSetupViewModel> makeVm(
    GameMode mode, {
      FakeCategoryRepository? categories,
    }) async {
  final firestore = FakeFirebaseFirestore();
  await firestore.doc('nicknames/omar').set({'uid': 'u2'});
  await firestore.doc('players/u2').set({
    'nickname': 'Omar',
    'email': 'o@b.c',
  });
  await firestore.doc('nicknames/sara').set({'uid': 'u1'});
  await firestore.doc('players/u1').set({
    'nickname': 'sara',
    'email': 'a@b.c',
  });

  final vm = GameSetupViewModel(
    mode,
    categoryRepository: categories ?? FakeCategoryRepository(),
    playerRepository: PlayerRepository(firestore),
    auth: FakeAuthRepository(db: unusedDatabase),
  );
  addTearDown(vm.dispose);
  await pumpEventQueue();
  return vm;
}

void main() {
  test('SET-03 finding an existing nickname sets the opponent', () async {
    final vm = await makeVm(GameMode.challenge);
    expect(vm.canStart, isFalse);

    vm.setOpponentQuery('  Omar ');
    await vm.findOpponent();

    expect(vm.opponent?.id, 'u2');
    expect(vm.opponentError, isNull);
    expect(vm.canStart, isTrue);
  });

  test('SET-04 unknown and own nicknames give an error', () async {
    final vm = await makeVm(GameMode.challenge);

    vm.setOpponentQuery('nobody');
    await vm.findOpponent();
    expect(vm.opponentError, "No player called 'nobody'");
    expect(vm.canStart, isFalse);

    vm.setOpponentQuery('sara');
    await vm.findOpponent();
    expect(vm.opponentError, "You can't challenge yourself");
    expect(vm.opponent, isNull);
    expect(vm.canStart, isFalse);
  });

  test('SET-05 buildConfig fills the category and the opponent', () async {
    final vm = await makeVm(GameMode.challenge);
    vm.setCategory(9, 'General Knowledge');
    vm.setOpponentQuery('omar');
    await vm.findOpponent();

    final config = vm.buildConfig();

    expect(config.mode, GameMode.challenge);
    expect(config.categoryId, 9);
    expect(config.category, 'General Knowledge');
    expect(config.opponentId, 'u2');
    expect(config.opponentName, 'Omar');
  });

  test('SET-06 pass and play rejects duplicate names', () async {
    final vm = await makeVm(GameMode.passAndPlay);

    vm.setPlayerName(0, 'Sara');
    vm.setPlayerName(1, 'sara ');
    expect(vm.isDuplicate(0), isTrue);
    expect(vm.isDuplicate(1), isTrue);
    expect(vm.canStart, isFalse);
    expect(vm.startHint, 'Enter a different name for every player');

    vm.setPlayerName(1, 'Omar');
    expect(vm.canStart, isTrue);
    expect(vm.startHint, isNull);
  });

  test('SET-07 question count is clamped to 5..50', () async {
    final vm = await makeVm(GameMode.solo);

    vm.setQuestionCount(3);
    expect(vm.questionCount, 5);

    vm.setQuestionCount(70);
    expect(vm.questionCount, 50);
  });

  test('SET-09 categories load into the view-model', () async {
    final vm = await makeVm(
      GameMode.solo,
      categories: FakeCategoryRepository(
        categories: const [Category(id: 9, name: 'General Knowledge')],
      ),
    );

    expect(vm.categoriesLoading, isFalse);
    expect(vm.categoriesError, isNull);
    expect(vm.categories.single.name, 'General Knowledge');
  });

  test('SET-10 a category error becomes a message', () async {
    final vm = await makeVm(
      GameMode.solo,
      categories: FakeCategoryRepository(
        error: ApiException.of(ApiErrorType.noInternet),
      ),
    );

    expect(vm.categoriesLoading, isFalse);
    expect(vm.categoriesError, 'No internet connection.');
  });
}