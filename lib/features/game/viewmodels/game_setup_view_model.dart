import 'package:flutter/foundation.dart';

import '../models/game_config.dart';

class GameSetupViewModel extends ChangeNotifier {
  GameSetupViewModel(GameMode initialMode) : mode = initialMode;

  static const categories = [
    'Any category',
    'General Knowledge',
    'Science & Nature',
    'History',
    'Geography',
    'Sports',
    'Entertainment: Film',
    'Entertainment: Music',
    'Science: Computers',
  ];
  static const difficulties = ['any', 'easy', 'medium', 'hard'];
  static const friends = ['Ezz', 'Ashry', 'Resha', 'Wello'];
  static const quickCounts = [5, 10, 20, 50];
  static const minQuestions = 5;
  static const maxQuestions = 50;
  static const minPlayers = 2;
  static const maxPlayers = 4;
  static const packName = 'My Movie Pack';

  GameMode mode;
  String category = categories.first;
  String difficulty = difficulties.first;
  int questionCount = 10;
  final List<String> players = ['', ''];
  String? opponent;

  static String difficultyLabel(String value) =>
      value[0].toUpperCase() + value.substring(1);

  void setMode(GameMode value) {
    mode = value;
    notifyListeners();
  }

  void setCategory(String value) {
    category = value;
    notifyListeners();
  }

  void setDifficulty(String value) {
    difficulty = value;
    notifyListeners();
  }

  void setQuestionCount(int value) {
    questionCount = value.clamp(minQuestions, maxQuestions);
    notifyListeners();
  }

  void addPlayer() {
    if (players.length >= maxPlayers) return;
    players.add('');
    notifyListeners();
  }

  void removePlayer(int index) {
    if (players.length <= minPlayers) return;
    players.removeAt(index);
    notifyListeners();
  }

  void setPlayerName(int index, String value) {
    players[index] = value;
    notifyListeners();
  }

  void setOpponent(String? value) {
    opponent = value;
    notifyListeners();
  }

  bool isDuplicate(int index) {
    final name = players[index].trim().toLowerCase();
    if (name.isEmpty) return false;
    for (var i = 0; i < players.length; i++) {
      if (i != index && players[i].trim().toLowerCase() == name) return true;
    }
    return false;
  }

  bool get canStart => switch (mode) {
    GameMode.passAndPlay =>
    players.every((p) => p.trim().isNotEmpty) &&
        !List.generate(players.length, isDuplicate).contains(true),
    GameMode.challenge => opponent != null,
    _ => true,
  };

  String? get startHint => switch (mode) {
    GameMode.passAndPlay when !canStart =>
    'Enter a different name for every player',
    GameMode.challenge when !canStart => 'Choose an opponent',
    _ => null,
  };

  String get summary {
    final first = mode == GameMode.customPack ? packName : category;
    return '$first · ${difficultyLabel(difficulty)} · $questionCount questions';
  }

  GameConfig buildConfig() {
    return GameConfig(
      mode: mode,
      category: mode == GameMode.customPack ? packName : category,
      difficulty: difficulty,
      questionCount: questionCount,
      players: mode == GameMode.passAndPlay
          ? players.map((p) => p.trim()).toList()
          : const [],
      packName: mode == GameMode.customPack ? packName : null,
      opponentName: mode == GameMode.challenge ? opponent : null,
    );
  }
}