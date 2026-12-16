import '../../../core/database/app_database.dart';
import '../../auth/repositories/auth_repository.dart';
import '../models/home_rules.dart' as rules;
import '../models/home_summary.dart';

class HomeRepository {
  HomeRepository(this._db, this._auth);

  final AppDatabase _db;
  final AuthRepository _auth;

  Future<HomeSummary> getSummary(DateTime now) async {
    final player = _auth.currentPlayer;
    if (player == null) return HomeSummary.empty;

    final db = await _db.database;
    final dayRows = await db.rawQuery(
      "SELECT DISTINCT date(played_at / 1000, 'unixepoch', 'localtime') AS day "
          'FROM matches WHERE player_id = ? ORDER BY day DESC LIMIT 400',
      [player.id],
    );
    final playedDays = [
      for (final row in dayRows) _parseDay(row['day'] as String),
    ];

    final midnight = rules.dayOf(now).millisecondsSinceEpoch;
    final scoreRows = await db.rawQuery(
      'SELECT score FROM matches '
          'WHERE player_id = ? AND is_daily = 1 AND played_at >= ? '
          'ORDER BY played_at DESC LIMIT 1',
      [player.id, midnight],
    );

    return HomeSummary(
      streakDays: rules.calculateStreak(playedDays, now),
      weekPlayed: rules.weekPlayed(playedDays, now),
      dailyScore: scoreRows.isEmpty ? null : scoreRows.first['score'] as int,
    );
  }

  DateTime _parseDay(String value) {
    final parts = value.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }
}