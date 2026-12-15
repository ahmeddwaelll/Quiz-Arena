enum GameMode { solo, passAndPlay, challenge, customPack }

class GameConfig {
  const GameConfig({
    required this.mode,
    this.category = 'Any category',
    this.categoryId,
    this.difficulty = 'any',
    this.questionCount = 10,
    this.players = const [],
    this.packName,
    this.packId,
    this.opponentName,
    this.opponentId,
    this.opponentScore,
    this.challengeId,
    this.isDaily = false,
  });

  final GameMode mode;
  final String category;
  final int? categoryId;
  final String difficulty;
  final int questionCount;
  final List<String> players;
  final String? packName;
  final String? packId;
  final String? opponentName;
  final String? opponentId;
  final int? opponentScore;
  final String? challengeId;
  final bool isDaily;
}