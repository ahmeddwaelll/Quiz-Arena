class HomeSummary {
  const HomeSummary({
    required this.streakDays,
    required this.weekPlayed,
    this.dailyScore,
  });

  static const empty = HomeSummary(
    streakDays: 0,
    weekPlayed: [false, false, false, false, false, false, false],
  );

  final int streakDays;
  final List<bool> weekPlayed;
  final int? dailyScore;
}