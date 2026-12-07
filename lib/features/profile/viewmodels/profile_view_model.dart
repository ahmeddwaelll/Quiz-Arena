import 'package:flutter/foundation.dart';

class ProfileViewModel extends ChangeNotifier {
  final String nickname = 'Ezz';
  final DateTime memberSince = DateTime(2026, 10);
  final int globalRank = 27;
  final int gamesPlayed = 48;
  final int accuracyPercent = 72;
  final int bestStreak = 11;
  final int bestScore = 1340;
}
