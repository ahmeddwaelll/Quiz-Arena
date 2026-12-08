import 'package:flutter/foundation.dart';

/// Holds the Settings page's choices.
/// Milestone 1: kept in memory only (not saved). The theme is saved
/// separately by ThemeViewModel.
class SettingsViewModel extends ChangeNotifier {
  static const List<String> difficulties = ['Any', 'Easy', 'Medium', 'Hard'];

  bool soundEffects = true;
  bool readAloud = false;
  String defaultDifficulty = 'Any';
  bool notifyChallenge = true;
  bool notifyResults = true;
  bool notifyDaily = false;
  bool notifyStreak = true;

  // Each setter changes one value, then tells the page to redraw.
  void setSoundEffects(bool value) {
    soundEffects = value;
    notifyListeners();
  }

  void setReadAloud(bool value) {
    readAloud = value;
    notifyListeners();
  }

  void setDefaultDifficulty(String value) {
    defaultDifficulty = value;
    notifyListeners();
  }

  void setNotifyChallenge(bool value) {
    notifyChallenge = value;
    notifyListeners();
  }

  void setNotifyResults(bool value) {
    notifyResults = value;
    notifyListeners();
  }

  void setNotifyDaily(bool value) {
    notifyDaily = value;
    notifyListeners();
  }

  void setNotifyStreak(bool value) {
    notifyStreak = value;
    notifyListeners();
  }
}
