import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/sync/sync_service.dart';
import '../../../core/utils/ids.dart';
import '../models/game_config.dart';
import '../models/game_result.dart';
import '../models/question.dart';
import '../repositories/match_repository.dart';
import '../repositories/question_repository.dart';

enum AnswerState {
  normal, // before answering, tappable
  removed, // hidden by 50/50
  correct, // picked and right
  wrong, // picked and wrong
  revealed, // right answer, not picked
  disabled, // locked after answering
}

enum GamePhase { loading, error, playing, finished }

class QuestionViewModel extends ChangeNotifier {
  QuestionViewModel(
    this.config,
    this._questionRepository,
    this._matchRepository,
    this._syncService,
  )
      : players = config.mode == GameMode.passAndPlay && config.players.isNotEmpty
            ? config.players
            : const ['You'] {
    for (final player in players) {
      _scores[player] = 0;
      _streaks[player] = 0;
    }
  }

  static const int secondsPerQuestion = 20;

  final GameConfig config;
  final QuestionRepository _questionRepository;
  final MatchRepository _matchRepository;
  final SyncService _syncService;
  final List<String> players;
  List<Question> questions = [];

  GamePhase _phase = GamePhase.loading;
  String? _errorMessage;
  bool _disposed = false;
  Future<GameResult>? _finishing;

  int _currentIndex = 0;
  int _remainingSeconds = secondsPerQuestion;
  int? _selectedIndex; 
  bool _isRevealed = false;
  final Set<int> _removedOptions = {}; 
  final Set<String> _fiftyFiftyUsedBy = {};
  final Set<String> _skipUsedBy = {};
  final Map<String, int> _scores = {};
  final Map<String, int> _streaks = {};
  int _currentPlayerIndex = 0;
  final List<AnswerRecord> _answers = [];
  bool _isFinished = false;
  int _lastPoints = 0;

  Timer? _timer;
  final Random _random = Random();

  GamePhase get phase => _phase;
  String? get errorMessage => _errorMessage;

  Question get currentQuestion => questions[_currentIndex];
  int get remainingSeconds => _remainingSeconds;
  int? get selectedIndex => _selectedIndex;
  bool get isRevealed => _isRevealed;
  Set<int> get removedOptions => Set.unmodifiable(_removedOptions);
  bool get isFinished => _isFinished;

  int get questionNumber => _currentIndex + 1;
  int get totalQuestions => questions.length;

  double get progress => _currentIndex / questions.length;

  bool get isLastQuestion => _currentIndex == questions.length - 1;

  bool get isTimeUp => _isRevealed && _selectedIndex == null;

  bool get isPassAndPlay => config.mode == GameMode.passAndPlay;

  String get currentPlayer => players[_currentPlayerIndex];
  int get currentScore => _scores[currentPlayer]!;
  int get currentStreak => _streaks[currentPlayer]!;

  bool get canUseFiftyFifty =>
      !_isRevealed && !_fiftyFiftyUsedBy.contains(currentPlayer);
  bool get canSkip => !_isRevealed && !_skipUsedBy.contains(currentPlayer);

  int get lastPoints => _lastPoints;

  bool get answeredCorrectly => _selectedIndex == currentQuestion.correctIndex;

  AnswerState optionState(int index) {
    if (_removedOptions.contains(index)) return AnswerState.removed;
    if (!_isRevealed) return AnswerState.normal;

    final isRightAnswer = index == currentQuestion.correctIndex;
    if (index == _selectedIndex) {
      return isRightAnswer ? AnswerState.correct : AnswerState.wrong;
    }
    if (isRightAnswer) return AnswerState.revealed;
    return AnswerState.disabled;
  }

  Future<void> start() async {
    _phase = GamePhase.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      questions = await _questionRepository.loadQuestions(config);
      if (_disposed) return;
      _phase = GamePhase.playing;
      _startTimer();
    } on ApiException catch (e) {
      if (_disposed) return;
      _phase = GamePhase.error;
      _errorMessage = e.message;
    } catch (e) {
      if (_disposed) return;
      _phase = GamePhase.error;
      _errorMessage = 'Something went wrong. Please try again.';
    }
    notifyListeners();
  }

  void retry() => start();

  void selectAnswer(int index) {
    if (_isRevealed || _removedOptions.contains(index)) return;

    _timer?.cancel();
    _selectedIndex = index;
    _isRevealed = true;

    if (index == currentQuestion.correctIndex) {
      final streak = currentStreak + 1;
      _streaks[currentPlayer] = streak;
      _lastPoints = _pointsFor(streak);
      _scores[currentPlayer] = currentScore + _lastPoints;
    } else {
      _streaks[currentPlayer] = 0;
      _lastPoints = 0;
    }

    _record(chosenIndex: index);
    notifyListeners();
  }

  void useFiftyFifty() {
    if (!canUseFiftyFifty) return;

    final wrong = [0, 1, 2, 3]..remove(currentQuestion.correctIndex);
    wrong.shuffle(_random);
    _removedOptions.addAll(wrong.take(2));
    _fiftyFiftyUsedBy.add(currentPlayer);
    notifyListeners();
  }

  void skip() {
    if (!canSkip) return;

    _timer?.cancel();
    _skipUsedBy.add(currentPlayer);
    _streaks[currentPlayer] = 0;
    _record(chosenIndex: null, skipped: true);
    _goToNextQuestion();
  }

  void next() {
    if (!_isRevealed) return;
    _goToNextQuestion();
  }

  GameResult buildResult() => GameResult(
        id: newId(),
        playedAt: DateTime.now(),
        config: config,
        answers: List.unmodifiable(_answers),
        scores: Map.unmodifiable(_scores),
      );

  // Called once the last question is done. A second call (double tap)
  // gets the same result, so the game is saved only once.
  Future<GameResult> finish() => _finishing ??= _saveAndSync();

  Future<GameResult> _saveAndSync() async {
    _timer?.cancel();
    _phase = GamePhase.finished;
    notifyListeners();

    final result = buildResult();
    try {
      await _matchRepository.save(result);
      unawaited(_syncService.syncNow());
    } catch (e) {
      // A failed save must not stop the player from seeing the results.
      debugPrint('Could not save the game: $e');
    }
    return result;
  }

  int _pointsFor(int streak) {
    final points = 10 + _remainingSeconds;
    return streak >= 3 ? (points * 1.5).round() : points;
  }

  void _record({required int? chosenIndex, bool skipped = false}) {
    _answers.add(AnswerRecord(
      question: currentQuestion,
      chosenIndex: chosenIndex,
      timeTaken: Duration(seconds: secondsPerQuestion - _remainingSeconds),
      skipped: skipped,
      playerName: isPassAndPlay ? currentPlayer : null,
    ));
  }

  void _startTimer() {
    _timer?.cancel();
    _remainingSeconds = secondsPerQuestion;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    _remainingSeconds--;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = 0;
      _onTimeUp();
    }
    notifyListeners();
  }

  void _onTimeUp() {
    _timer?.cancel();
    _isRevealed = true;
    _streaks[currentPlayer] = 0;
    _lastPoints = 0;
    _record(chosenIndex: null);
  }

  void _goToNextQuestion() {
    if (isLastQuestion) {
      _isFinished = true;
      notifyListeners();
      return;
    }

    _currentIndex++;
    _selectedIndex = null;
    _isRevealed = false;
    _lastPoints = 0;
    _removedOptions.clear();
    _currentPlayerIndex = (_currentPlayerIndex + 1) % players.length;
    _startTimer();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
