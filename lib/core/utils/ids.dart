import 'dart:convert';
import 'dart:math';

final _random = Random.secure();

/// Offline ID for matches and packs, safe as a Firestore document ID.
String newId() {
  final time = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final bytes = List.generate(12, (_) => _random.nextInt(256));
  return '$time-${base64Url.encode(bytes)}';
}

/// Calendar arithmetic keeps the local Monday stable across DST changes.
String weekIdFor(DateTime date) {
  final local = date.toLocal();
  final monday = DateTime.utc(
    local.year,
    local.month,
    local.day - local.weekday + DateTime.monday,
  );
  return monday.toIso8601String().split('T').first;
}
