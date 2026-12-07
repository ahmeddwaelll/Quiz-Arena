enum GameMode { solo, passAndPlay, challenge, customPack }

class GameConfig {
  const GameConfig({
    required this.mode,
    this.category = 'Any category',
    this.difficulty = 'any',
    this.questionCount = 10,
    this.players = const [],
    this.packName,
    this.opponentName,
  });

  final GameMode mode;
  final String category;
  final String difficulty;
  final int questionCount;
  final List<String> players;
  final String? packName;
  final String? opponentName;
}