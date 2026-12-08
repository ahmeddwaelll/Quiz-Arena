import 'package:flutter/foundation.dart';

import '../../game/models/game_config.dart';
import '../models/category_accuracy.dart';
import '../models/challenge.dart';
import '../models/match_summary.dart';

enum ChallengeTab { received, sent }

enum AccuracyMode { byCategory, lastSevenGames }

class ProfileViewModel extends ChangeNotifier {
  final String nickname = 'Ezz';
  final DateTime memberSince = DateTime(2026, 10);
  final int globalRank = 27;
  final int gamesPlayed = 48;
  final int accuracyPercent = 72;
  final int bestStreak = 11;
  final int bestScore = 1340;

  final categoryAccuracy = const [
    CategoryAccuracy('General Knowledge', 79),
    CategoryAccuracy('Science & Nature', 78),
    CategoryAccuracy('Geography', 75),
    CategoryAccuracy('History', 67),
    CategoryAccuracy('Sports', 71),
  ];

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
  static const _sampleMatches = [
    (GameMode.solo, 'Geography', 820, 8),
    (GameMode.challenge, 'Sports', 900, 9),
    (GameMode.customPack, 'History', 740, 7),
    (GameMode.passAndPlay, 'General Knowledge', 690, 6),
    (GameMode.solo, 'Science & Nature', 830, 8),
    (GameMode.challenge, 'History', 650, 6),
    (GameMode.customPack, 'Geography', 790, 7),
    (GameMode.passAndPlay, 'Sports', 700, 7),
    (GameMode.solo, 'General Knowledge', 910, 9),
    (GameMode.challenge, 'Science & Nature', 770, 7),
  ];

  final matchHistory = List<MatchSummary>.unmodifiable(
    _sampleMatches.indexed.map((entry) {
      final (index, (mode, category, score, correctCount)) = entry;
      return MatchSummary(
        mode: mode,
        category: category,
        date: DateTime(2026, 12, 2).subtract(Duration(days: index)),
        score: score,
        correctCount: correctCount,
        questionCount: 10,
      );
    }),
  );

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
