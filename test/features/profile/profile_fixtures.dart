import 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
import 'package:quiz_arena/features/challenges/models/challenge.dart';
import 'package:quiz_arena/core/sync/connectivity_service.dart';

import '../../helpers/sample_data.dart';

export 'package:quiz_arena/features/challenges/repositories/challenge_repository.dart';
export 'package:quiz_arena/core/sync/connectivity_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:quiz_arena/features/leaderboard/repositories/leaderboard_repository.dart';
import 'package:quiz_arena/features/leaderboard/models/leaderboard_entry.dart';
import 'package:quiz_arena/features/profile/repositories/profile_repository.dart';
import 'package:quiz_arena/features/profile/models/category_accuracy.dart';
import 'package:quiz_arena/features/profile/models/profile_stats.dart';
import 'package:quiz_arena/features/profile/models/match_summary.dart';
import 'package:quiz_arena/features/game/models/game_config.dart';

import '../../helpers/fakes.dart';

export 'package:quiz_arena/features/profile/repositories/profile_repository.dart';

class SavedProfile extends Fake implements ProfileRepository {
  @override
  Future<ProfileStats> stats() async => const ProfileStats(
    gamesPlayed: 48,
    accuracyPercent: 72,
    bestStreak: 11,
    bestScore: 1340,
  );
  @override
  Future<List<CategoryAccuracy>> categoryAccuracy() async => const [
    CategoryAccuracy('General Knowledge', 79),
    CategoryAccuracy('Science & Nature', 78),
    CategoryAccuracy('Geography', 75),
    CategoryAccuracy('History', 67),
    CategoryAccuracy('Sports', 71),
  ];
  @override
  Future<List<MatchSummary>> history({int limit = 50}) async => [
    for (final (i, n) in [8, 9, 7, 6, 8, 6, 7].indexed)
      MatchSummary(
        mode: GameMode.solo,
        category: 'Sports',
        date: DateTime(2026, 12, 10 - i),
        score: n * 100,
        correctCount: n,
        questionCount: 10,
      ),
  ];
}

class _Ranks extends Fake implements LeaderboardRepository {
  @override
  Future<LeaderboardEntry?> myGlobal(String uid) async =>
      const LeaderboardEntry(
        rank: 27,
        nickname: 'sara',
        score: 120,
        gamesPlayed: 2,
      );
}

class Network extends Fake implements ConnectivityService {
  bool online = true;
  @override
  Future<bool> isOnline() async => online;
}

class Invitations extends Fake implements ChallengeRepository {
  bool empty = false;
  Challenge _item(String id, {bool sent = false, int? score}) => Challenge(
    id: id,
    fromId: sent ? 'u1' : 'u2',
    fromNickname: sent ? 'sara' : 'Mariam Adel',
    toId: sent ? 'u2' : 'u1',
    toNickname: sent ? 'Mariam Adel' : 'sara',
    category: 'Science & Nature',
    difficulty: 'easy',
    questions: sampleQuestions(10, category: 'Science & Nature'),
    fromScore: 760,
    toScore: score,
    createdAt: DateTime(2026),
  );
  @override
  Future<List<Challenge>> received(String uid) async =>
      empty ? [] : [_item('new')];
  @override
  Future<List<Challenge>> sent(String uid) async => empty
      ? []
      : [_item('waiting', sent: true), _item('won', sent: true, score: 600)];
}

Widget withProfile(
  Widget child, {
  bool guest = false,
  Invitations? invitations,
  Network? network,
}) => MultiProvider(
  providers: [
    Provider<ChallengeRepository>.value(value: invitations ?? Invitations()),
    Provider<ConnectivityService>.value(value: network ?? Network()),
    Provider<AuthRepository>.value(
      value: FakeAuthRepository(
        db: unusedDatabase,
        player: guest ? sampleGuest : samplePlayer,
      ),
    ),
    Provider<LeaderboardRepository>.value(value: _Ranks()),
    Provider<ProfileRepository>.value(value: SavedProfile()),
  ],
  child: child,
);
