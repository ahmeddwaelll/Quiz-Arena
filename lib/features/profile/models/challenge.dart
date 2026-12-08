enum ChallengeStatus { newChallenge, waiting, won, lost }

class Challenge {
  const Challenge({
    required this.friend,
    required this.category,
    required this.questionCount,
    required this.score,
    required this.status,
  });

  final String friend;
  final String category;
  final int questionCount;
  final int score;
  final ChallengeStatus status;
}
