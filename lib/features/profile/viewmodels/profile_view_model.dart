import 'package:flutter/foundation.dart';

import '../../auth/models/player.dart';
import '../../leaderboard/repositories/leaderboard_repository.dart';
import '../models/profile_stats.dart';
import '../repositories/profile_repository.dart';
import '../models/category_accuracy.dart';
import '../../../core/sync/connectivity_service.dart';
import '../../challenges/models/challenge.dart';
import '../../challenges/repositories/challenge_repository.dart';
import '../models/match_summary.dart';

enum ChallengeTab { received, sent }

enum AccuracyMode { byCategory, lastSevenGames }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(
    this.player,
    this._profile,
    this._leaderboard,
    this._challenges,
    this._network,
  );

  final ChallengeRepository _challenges;
  final ConnectivityService _network;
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
    challengesLoading = !player.isGuest;
    challengesFailed = false;
    notifyListeners();
    await Future.wait([_loadLocal(request), _loadRemote(request)]);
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

  Future<void> _loadRemote(int request) async {
    if (player.isGuest) return;
    try {
      final online = await _network.isOnline();
      if (request != _request) return;
      if (!online) {
        challengesFailed = true;
      } else {
        await Future.wait([_loadRank(request), _loadChallenges(request)]);
      }
    } catch (_) {
      if (request != _request) return;
      challengesFailed = true;
    }
    if (request != _request) return;
    challengesLoading = false;
    notifyListeners();
  }

  Future<void> _loadChallenges(int request) async {
    final lists = await (
      _challenges.received(player.id),
      _challenges.sent(player.id),
    ).wait;
    if (request != _request) return;
    receivedChallenges = lists.$1;
    sentChallenges = lists.$2;
    challengesLoading = false;
    notifyListeners();
  }

  Future<void> _loadRank(int request) async {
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

  bool challengesLoading = false;
  bool challengesFailed = false;
  List<Challenge> receivedChallenges = const [];
  List<Challenge> sentChallenges = const [];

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
