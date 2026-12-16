class LeaderboardEntry {
  const LeaderboardEntry({
    this.uid,
    required this.rank,
    required this.nickname,
    required this.score,
    required this.gamesPlayed,
    this.isCurrentUser = false,
  });

  final String? uid;
  final int rank;
  final String nickname;
  final int score;
  final int gamesPlayed;
  final bool isCurrentUser;

  String get initials => nickname
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0])
      .join()
      .toUpperCase();
}
