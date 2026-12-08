class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.nickname,
    required this.score,
    required this.gamesPlayed,
    this.isCurrentUser = false,
  });

  final int rank;
  final String nickname;
  final int score;
  final int gamesPlayed;
  final bool isCurrentUser;

  String get initials =>
      nickname.split(' ').take(2).map((word) => word[0]).join().toUpperCase();
}
