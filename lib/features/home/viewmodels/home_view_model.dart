import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../auth/repositories/auth_repository.dart';
import '../../game/models/category.dart';
import '../../game/models/game_config.dart';
import '../../game/repositories/category_repository.dart';
import '../models/home_rules.dart';
import '../models/home_summary.dart';
import '../repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required HomeRepository homeRepository,
    required CategoryRepository categoryRepository,
    required AuthRepository auth,
    DateTime Function()? clock,
  }) : _homeRepository = homeRepository,
        _categoryRepository = categoryRepository,
        _auth = auth,
        _clock = clock ?? DateTime.now {
    final now = _clock();
    _day = dayOf(now);
    timeLeft = formatCountdown(timeUntilMidnight(now));
    load();
  }

  final HomeRepository _homeRepository;
  final CategoryRepository _categoryRepository;
  final AuthRepository _auth;
  final DateTime Function() _clock;

  bool loading = true;
  String? error;
  HomeSummary summary = HomeSummary.empty;
  Category? dailyCategory;
  late String timeLeft;

  late DateTime _day;
  Timer? _timer;
  bool _disposed = false;

  String get playerName => _auth.currentPlayer?.nickname ?? 'Guest';
  String get initials => playerName.isEmpty ? '?' : playerName[0].toUpperCase();
  int get streakDays => summary.streakDays;
  List<bool> get weekPlayed => summary.weekPlayed;
  int? get dailyScore => summary.dailyScore;
  int get dailyQuestionCount => dailyQuestionCountValue;
  String get dailyDifficultyLabel =>
      dailyDifficulty[0].toUpperCase() + dailyDifficulty.substring(1);

  GameConfig? get dailyConfig {
    final category = dailyCategory;
    if (category == null) return null;
    return GameConfig(
      mode: GameMode.solo,
      category: category.name,
      categoryId: category.id,
      difficulty: dailyDifficulty,
      questionCount: dailyQuestionCountValue,
      isDaily: true,
    );
  }

  Future<void> load() async {
    final now = _clock();
    _day = dayOf(now);
    try {
      summary = await _homeRepository.getSummary(now);
      List<Category> categories;
      try {
        categories = await _categoryRepository.getCategories();
      } catch (_) {
        categories = const [];
      }
      dailyCategory = dailyCategoryFor(now, categories);
      error = null;
    } catch (_) {
      error = 'Could not load your progress.';
    }
    if (_disposed) return;
    loading = false;
    timeLeft = formatCountdown(timeUntilMidnight(_clock()));
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  Future<void> refresh() => load();

  Future<void> retry() {
    loading = true;
    error = null;
    notifyListeners();
    return load();
  }

  void _tick() {
    final now = _clock();
    if (dayOf(now) != _day) {
      load();
      return;
    }
    timeLeft = formatCountdown(timeUntilMidnight(now));
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}