import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../core/network/api_exception.dart';
import '../../auth/models/auth_exception.dart';
import '../../auth/models/player.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../auth/repositories/player_repository.dart';
import '../models/category.dart';
import '../models/game_config.dart';
import '../repositories/category_repository.dart';

class GameSetupViewModel extends ChangeNotifier {
  GameSetupViewModel(
      GameMode initialMode, {
        required CategoryRepository categoryRepository,
        required PlayerRepository playerRepository,
        required AuthRepository auth,
      }) : mode = initialMode == GameMode.customPack ? GameMode.solo : initialMode,
        _categoryRepository = categoryRepository,
        _playerRepository = playerRepository,
        _auth = auth {
    loadCategories();
  }

  static const anyCategory = 'Any category';
  static const difficulties = ['any', 'easy', 'medium', 'hard'];
  static const quickCounts = [5, 10, 20, 50];
  static const minQuestions = 5;
  static const maxQuestions = 50;
  static const minPlayers = 2;
  static const maxPlayers = 4;

  final CategoryRepository _categoryRepository;
  final PlayerRepository _playerRepository;
  final AuthRepository _auth;

  GameMode mode;
  String category = anyCategory;
  int? categoryId;
  String difficulty = difficulties.first;
  int questionCount = 10;
  final List<String> players = ['', ''];

  bool categoriesLoading = true;
  String? categoriesError;
  List<Category> categories = const [];

  String opponentQuery = '';
  bool opponentSearching = false;
  String? opponentError;
  Player? opponent;

  bool _disposed = false;

  static String difficultyLabel(String value) =>
      value[0].toUpperCase() + value.substring(1);

  bool get isGuest => _auth.currentPlayer?.isGuest ?? false;

  Future<void> loadCategories() async {
    categoriesLoading = true;
    categoriesError = null;
    notifyListeners();
    try {
      categories = await _categoryRepository.getCategories();
    } catch (e) {
      categoriesError = ApiException.from(e).message;
    }
    categoriesLoading = false;
    _notify();
  }

  Future<void> retryCategories() => loadCategories();

  void setMode(GameMode value) {
    mode = value;
    notifyListeners();
  }

  void setCategory(int? id, String name) {
    categoryId = id;
    category = name;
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

  void setOpponentQuery(String value) {
    opponentQuery = value;
    if (opponent != null || opponentError != null) {
      opponent = null;
      opponentError = null;
      notifyListeners();
    }
  }

  Future<void> findOpponent() async {
    final name = opponentQuery.trim();
    if (name.isEmpty || opponentSearching) return;
    opponentSearching = true;
    opponentError = null;
    opponent = null;
    notifyListeners();
    try {
      final player = await _playerRepository.findByNickname(name);
      if (player == null) {
        opponentError = "No player called '$name'";
      } else if (player.id == _auth.currentPlayer?.id) {
        opponentError = "You can't challenge yourself";
      } else {
        opponent = player;
      }
    } on AuthException catch (e) {
      opponentError = e.message;
    } catch (_) {
      opponentError = 'Something went wrong. Please try again.';
    }
    opponentSearching = false;
    _notify();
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
    GameMode.challenge => !isGuest && opponent != null,
    _ => true,
  };

  String? get startHint => switch (mode) {
    GameMode.passAndPlay when !canStart =>
    'Enter a different name for every player',
    GameMode.challenge when !isGuest && !canStart => 'Find an opponent first',
    _ => null,
  };

  String get summary =>
      '$category · ${difficultyLabel(difficulty)} · $questionCount questions';

  GameConfig buildConfig() {
    return GameConfig(
      mode: mode,
      category: category,
      categoryId: categoryId,
      difficulty: difficulty,
      questionCount: questionCount,
      players: mode == GameMode.passAndPlay
          ? players.map((p) => p.trim()).toList()
          : const [],
      opponentId: mode == GameMode.challenge ? opponent?.id : null,
      opponentName: mode == GameMode.challenge ? opponent?.nickname : null,
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}