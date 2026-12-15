import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';
import 'package:quiz_arena/features/game/viewmodels/question_view_model.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/game_fakes.dart';

const solo = GameConfig(mode: GameMode.solo);

// A solo game with fake repositories (questions take 1 s to load).
QuestionViewModel newGame({
  FakeMatchRepository? matches,
  FakeSyncService? sync,
}) => QuestionViewModel(
  solo,
  FakeQuestionRepository(),
  matches ?? FakeMatchRepository(),
  sync ?? FakeSyncService(db: unusedDatabase),
);

// A solo game that has loaded its questions.
QuestionViewModel startGame(FakeAsync async) {
  final vm = newGame()..start();
  async.elapse(const Duration(seconds: 1));
  return vm;
}

int rightAnswer(QuestionViewModel vm) => vm.currentQuestion.correctIndex;

void main() {
  test('GVM-01 loading first; the timer starts only when playing', () {
    fakeAsync((async) {
      final vm = newGame()..start();
      expect(vm.phase, GamePhase.loading);

      async.elapse(const Duration(milliseconds: 900));
      expect(vm.phase, GamePhase.loading);
      expect(vm.remainingSeconds, 20);

      async.elapse(const Duration(milliseconds: 100));
      expect(vm.phase, GamePhase.playing);
      async.elapse(const Duration(seconds: 1));
      expect(vm.remainingSeconds, 19);
      vm.dispose();
    });
  });

  test('GVM-03 correct answer with 12 s left, streak 1: +22', () {
    fakeAsync((async) {
      final vm = startGame(async);
      async.elapse(const Duration(seconds: 8));

      vm.selectAnswer(rightAnswer(vm));

      expect(vm.lastPoints, 22);
      expect(vm.currentScore, 22);
      vm.dispose();
    });
  });

  test('GVM-04 third correct in a row with 10 s left: 30', () {
    fakeAsync((async) {
      final vm = startGame(async);
      vm.selectAnswer(rightAnswer(vm));
      vm.next();
      vm.selectAnswer(rightAnswer(vm));
      vm.next();
      async.elapse(const Duration(seconds: 10));

      vm.selectAnswer(rightAnswer(vm));

      expect(vm.currentStreak, 3);
      expect(vm.lastPoints, 30);
      vm.dispose();
    });
  });

  test('GVM-06 50/50 always removes 2 answers, never the right one', () {
    fakeAsync((async) {
      for (var i = 0; i < 50; i++) {
        final vm = startGame(async);

        vm.useFiftyFifty();

        expect(vm.removedOptions.length, 2);
        expect(vm.removedOptions, isNot(contains(rightAnswer(vm))));
        vm.dispose();
      }
    });
  });

  test('GVM-10 last question, then finish(): saved once, upload started', () {
    fakeAsync((async) {
      final matches = FakeMatchRepository();
      final sync = FakeSyncService(db: unusedDatabase);
      final vm = newGame(matches: matches, sync: sync)..start();
      async.elapse(const Duration(seconds: 1));

      for (var i = 0; i < 10; i++) {
        vm.selectAnswer(rightAnswer(vm));
        vm.next();
      }
      expect(vm.isFinished, true);

      vm.finish();
      vm.finish(); // double tap
      async.flushMicrotasks();

      expect(vm.phase, GamePhase.finished);
      expect(matches.saved.length, 1);
      expect(sync.syncCalls, 1);
      vm.dispose();
    });
  });
}
