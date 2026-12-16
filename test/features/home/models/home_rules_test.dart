import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/game/models/category.dart';
import 'package:quiz_arena/features/home/models/home_rules.dart';

void main() {
  final today = DateTime(2026, 12, 15, 10, 30);

  test('HOME-01 played today, yesterday and the day before: streak 3', () {
    final played = [
      today,
      DateTime(2026, 12, 14, 23, 59),
      DateTime(2026, 12, 13, 8),
    ];

    expect(calculateStreak(played, today), 3);
  });

  test('HOME-02 not played yet today: the streak is still alive', () {
    final played = [DateTime(2026, 12, 14, 20), DateTime(2026, 12, 13, 9)];

    expect(calculateStreak(played, today), 2);
  });

  test('HOME-03 last game 2 days ago: streak 0', () {
    expect(calculateStreak([DateTime(2026, 12, 13, 18)], today), 0);
  });

  test('HOME-04 daily category is stable and moves on the next day', () {
    const categories = [
      Category(id: 11, name: 'Film'),
      Category(id: 9, name: 'General Knowledge'),
      Category(id: 10, name: 'Books'),
    ];
    const ids = [9, 10, 11];

    final first = dailyCategoryFor(DateTime(2026, 12, 15, 8), categories)!;
    final later = dailyCategoryFor(DateTime(2026, 12, 15, 23), categories)!;
    final reordered = dailyCategoryFor(
      DateTime(2026, 12, 15, 8),
      categories.reversed.toList(),
    )!;
    final next = dailyCategoryFor(DateTime(2026, 12, 16), categories)!;

    expect(later.id, first.id);
    expect(reordered.id, first.id);
    expect(next.id, ids[(ids.indexOf(first.id) + 1) % ids.length]);
    expect(dailyCategoryFor(DateTime(2026, 12, 15), const []), isNull);
  });

  test('HOME-07 a gap breaks the streak', () {
    final played = [today, DateTime(2026, 12, 13)];

    expect(calculateStreak(played, today), 1);
  });

  test('HOME-08 week dots run Monday to Sunday of this week only', () {
    final played = [
      DateTime(2026, 12, 14),
      DateTime(2026, 12, 15),
      DateTime(2026, 12, 10),
    ];

    expect(weekPlayed(played, today), [
      true,
      true,
      false,
      false,
      false,
      false,
      false,
    ]);
  });

  test('HOME-09 countdown to midnight is formatted as HH:MM:SS', () {
    expect(
      timeUntilMidnight(DateTime(2026, 12, 15, 23)),
      const Duration(hours: 1),
    );
    expect(
      formatCountdown(const Duration(hours: 5, minutes: 42, seconds: 10)),
      '05:42:10',
    );
  });
}