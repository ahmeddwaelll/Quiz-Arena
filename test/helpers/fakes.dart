import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/core/sync/connectivity_service.dart';
import 'package:quiz_arena/core/sync/sync_service.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';
import 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
import 'package:quiz_arena/features/game/models/question.dart';
import 'package:quiz_arena/features/game/repositories/match_repository.dart';
import 'package:quiz_arena/features/leaderboard/repositories/leaderboard_repository.dart';
import 'package:quiz_arena/features/packs/models/question_pack.dart';
import 'package:quiz_arena/features/packs/repositories/pack_repository.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';

import 'fake_firebase.dart';
import 'sample_data.dart';

// Shared fakes. Add yours here.

/// The real AuthRepository on fake Firebase, already signed in as [player]
/// (default [samplePlayer]), or signed out with `signedIn: false`.
///
/// ```dart
/// final auth = FakeAuthRepository(db: await openTestDatabase());
/// ```
class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({
    required AppDatabase db,
    Player? player,
    bool signedIn = true,
  }) : super(
         fakeAuth(signedIn: signedIn, uid: (player ?? samplePlayer).id),
         FakeFirebaseFirestore(),
         db,
       ) {
    currentPlayer = signedIn ? (player ?? samplePlayer) : null;
  }
}

/// Network state for ConnectivityService: [current] is what a check returns,
/// add to [changes] to simulate Wi-Fi going on or off.
///
/// ```dart
/// final network = FakeConnectivity();
/// final connectivity = ConnectivityService(network);
/// network.changes.add([ConnectivityResult.wifi]); // back online
/// ```
class FakeConnectivity implements Connectivity {
  List<ConnectivityResult> current = [ConnectivityResult.none];
  final changes = StreamController<List<ConnectivityResult>>();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}

/// Counts [syncNow] calls and uploads nothing, e.g. to check that a page
/// asks for a sync after a game.
///
/// ```dart
/// final sync = FakeSyncService(db: await openTestDatabase());
/// // ... finish a game ...
/// expect(sync.syncCalls, 1);
/// ```
class FakeSyncService extends SyncService {
  FakeSyncService({required AppDatabase db, this.pending = 0})
    : super(
        db,
        ConnectivityService(FakeConnectivity()),
        LeaderboardRepository(FakeFirebaseFirestore()),
        ChallengeRepository(FakeFirebaseFirestore()),
        MatchRepository(db, FakeAuthRepository(db: db)),
        FakeAuthRepository(db: db),
      );

  /// What [pendingCount] returns.
  final int pending;
  int syncCalls = 0;

  @override
  void start() {}

  @override
  Future<void> syncNow() async => syncCalls++;

  @override
  Future<int> pendingCount() async => pending;
}

/// A database that is never opened, for fakes that don't touch SQLite.
final unusedDatabase = AppDatabase(
  opener: () => throw StateError('This test should not open the database'),
);

/// Packs kept in memory, for widget tests (no SQLite, no Firestore).
/// Each pack gets [sampleQuestions] matching its questionCount.
///
/// ```dart
/// final packs = FakePackRepository([samplePack(), samplePack(id: 'p2', isMine: false)]);
/// await pumpPage(tester, const PacksPage(), providers: [
///   Provider<PackRepository>.value(value: packs),
///   Provider<AuthRepository>.value(value: FakeAuthRepository(db: unusedDatabase)),
/// ]);
/// ```
class FakePackRepository extends PackRepository {
  FakePackRepository([List<QuestionPack> packs = const []])
    : super(
        unusedDatabase,
        FakeFirebaseFirestore(),
        FakeAuthRepository(db: unusedDatabase),
        PlayerRepository(FakeFirebaseFirestore()),
      ) {
    for (final pack in packs) {
      this.packs.add(pack);
      questions[pack.id] = sampleQuestions(pack.questionCount);
    }
  }

  final List<QuestionPack> packs = [];
  final Map<String, List<Question>> questions = {};

  /// When set, reading the lists throws it (to test the error state).
  Object? error;

  @override
  Future<List<QuestionPack>> myPacks() async {
    if (error != null) throw error!;
    return packs.where((p) => p.isMine).toList();
  }

  @override
  Future<List<QuestionPack>> sharedPacks() async {
    if (error != null) throw error!;
    return packs.where((p) => !p.isMine).toList();
  }

  @override
  Future<List<Question>> getQuestions(String packId) async =>
      questions[packId] ?? [];

  @override
  Future<QuestionPack> savePack(
    QuestionPack pack,
    List<Question> questions,
  ) async {
    PackRepository.checkQuestions(questions); // same rule as the real one
    final saved = pack.copyWith(
      id: pack.id.isEmpty ? 'p${packs.length + 1}' : null,
      questionCount: questions.length,
    );
    packs
      ..removeWhere((p) => p.id == saved.id)
      ..add(saved);
    this.questions[saved.id] = questions;
    return saved;
  }

  @override
  Future<void> deletePack(String packId) async {
    packs.removeWhere((p) => p.id == packId);
    questions.remove(packId);
  }

  @override
  Future<String> share(String packId, List<String> friendNicknames) async =>
      'QA-TEST';

  @override
  Future<QuestionPack> importByCode(String code) async =>
      throw const PackException('No pack with this code');

  @override
  Future<void> refreshShared() async {}
}
