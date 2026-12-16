import 'package:flutter/foundation.dart';

import '../../auth/models/player.dart';
import '../../leaderboard/repositories/leaderboard_repository.dart';
import '../models/profile_stats.dart';
import '../repositories/profile_repository.dart';
import '../models/category_accuracy.dart';
import '../models/challenge.dart';
import '../models/match_summary.dart';

enum ChallengeTab { received, sent }

enum AccuracyMode { byCategory, lastSevenGames }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this.player, this._profile, this._leaderboard);

  final Player player;
  final ProfileRepository _profile;
  final LeaderboardRepository _leaderboard;
  String get nickname => player.nickname;
  DateTime get memberSince => player.createdAt;
  int? globalRank;
  late ProfileStats stats;
  List<CategoryAccuracy> categoryAccuracy = const [];
  List<MatchSummary> matchHistory = const [];
  bool loading = true;
  bool failed = false;
  int _request = 0;

  Future<void> refresh() async {
    final request = ++_request;
    if (failed) loading = true;
    failed = false;
    globalRank = null;
    notifyListeners();
    await Future.wait([_loadLocal(request), _loadRank(request)]);
  }

  Future<void> _loadLocal(int request) async {
    try {
      final result = await (
        _profile.stats(),
        _profile.categoryAccuracy(),
        _profile.history(),
      ).wait;
      if (request != _request) return;
      stats = result.$1;
      categoryAccuracy = result.$2;
      matchHistory = result.$3;
    } catch (_) {
      if (request != _request) return;
      failed = true;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _loadRank(int request) async {
    if (player.isGuest) return;
    try {
      final entry = await _leaderboard.myGlobal(player.id);
      if (request != _request) return;
      globalRank = entry?.rank;
      notifyListeners();
    } catch (_) {
      // Local profile data remains usable without a network connection.
    }
  }

  @override
  void dispose() {
    _request++;
    super.dispose();
  }

  Iterable<MatchSummary> get recentAccuracyMatches => matchHistory.take(7);

  AccuracyMode _accuracyMode = AccuracyMode.byCategory;
  AccuracyMode get accuracyMode => _accuracyMode;

  void selectAccuracyMode(AccuracyMode mode) {
    if (mode == _accuracyMode) return;
    _accuracyMode = mode;
    notifyListeners();
  }

  final receivedChallenges = const [
    Challenge(
      friend: 'Mariam Adel',
      category: 'Science & Nature',
      questionCount: 10,
      score: 760,
      status: ChallengeStatus.newChallenge,
    ),
    Challenge(
      friend: 'Omar Nabil',
      category: 'History',
      questionCount: 5,
      score: 420,
      status: ChallengeStatus.newChallenge,
    ),
  ];

  final sentChallenges = const [
    Challenge(
      friend: 'Lina Samir',
      category: 'Geography',
      questionCount: 10,
      score: 810,
      status: ChallengeStatus.waiting,
    ),
    Challenge(
      friend: 'Nour Tarek',
      category: 'Sports',
      questionCount: 10,
      score: 900,
      status: ChallengeStatus.won,
    ),
    Challenge(
      friend: 'Karim Saad',
      category: 'History',
      questionCount: 10,
      score: 650,
      status: ChallengeStatus.lost,
    ),
  ];

  static const _recentMatchLimit = 3;
  ChallengeTab _challengeTab = ChallengeTab.received;
  ChallengeTab get challengeTab => _challengeTab;

  List<Challenge> get visibleChallenges =>
      _challengeTab == ChallengeTab.received
      ? receivedChallenges
      : sentChallenges;

  bool _showAllHistory = false;
  bool get showAllHistory => _showAllHistory;

  Iterable<MatchSummary> get visibleMatches =>
      _showAllHistory ? matchHistory : matchHistory.take(_recentMatchLimit);

  void selectChallengeTab(ChallengeTab tab) {
    if (tab == _challengeTab) return;
    _challengeTab = tab;
    notifyListeners();
  }

  void toggleHistory() {
    _showAllHistory = !_showAllHistory;
    notifyListeners();
  }
}
