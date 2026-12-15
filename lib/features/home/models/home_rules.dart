import '../../game/models/category.dart';

const dailyQuestionCountValue = 10;
const dailyDifficulty = 'medium';

DateTime dayOf(DateTime value) => DateTime(value.year, value.month, value.day);

int calculateStreak(Iterable<DateTime> playedDays, DateTime today) {
  final days = {for (final day in playedDays) dayOf(day)};
  var day = dayOf(today);
  if (!days.contains(day)) {
    day = DateTime(day.year, day.month, day.day - 1);
  }
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return streak;
}

List<bool> weekPlayed(Iterable<DateTime> playedDays, DateTime today) {
  final days = {for (final day in playedDays) dayOf(day)};
  final monday = DateTime(today.year, today.month, today.day - (today.weekday - 1));
  return List.generate(
    7,
        (i) => days.contains(DateTime(monday.year, monday.month, monday.day + i)),
  );
}

Category? dailyCategoryFor(DateTime date, List<Category> categories) {
  if (categories.isEmpty) return null;
  final sorted = [...categories]..sort((a, b) => a.id.compareTo(b.id));
  final days = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(1970)).inDays;
  return sorted[days % sorted.length];
}

Duration timeUntilMidnight(DateTime now) =>
    DateTime(now.year, now.month, now.day + 1).difference(now);

String formatCountdown(Duration value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(value.inHours)}:${two(value.inMinutes % 60)}:${two(value.inSeconds % 60)}';
}