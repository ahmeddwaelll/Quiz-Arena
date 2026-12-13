class ProfileStats {
  const ProfileStats({
    required this.gamesPlayed,
    required this.accuracyPercent,
    required this.bestStreak,
    required this.bestScore,
  });

  final int gamesPlayed;
  final int accuracyPercent;
  final int bestStreak;
  final int bestScore;
}
