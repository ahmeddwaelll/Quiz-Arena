import 'package:flutter/foundation.dart';

class HomeViewModel extends ChangeNotifier {
  final String playerName = 'Venom';
  final int streakDays = 7;
  final List<bool> weekPlayed = const [
    true,
    true,
    true,
    true,
    true,
    false,
    false,
  ];
  final String dailyCategory = 'Science & Nature';
  final String dailyDifficulty = 'Medium';
  final int dailyQuestionCount = 10;
  final String dailyTimeLeft = '05:42:10';
  final bool dailyCompleted = false;
  final int dailyScore = 820;

  String get initials => playerName.isEmpty ? '?' : playerName[0].toUpperCase();
}