import '../../../core/database/app_database.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../game/models/game_config.dart';
import '../models/category_accuracy.dart';
import '../models/match_summary.dart';
import '../models/profile_stats.dart';

class ProfileRepository {
  ProfileRepository(this.database, this.auth);

  final AppDatabase database;
  final AuthRepository auth;

  String get _uid =>
      auth.currentPlayer?.id ??
      (throw StateError('Sign in to view your profile.'));

  Future<ProfileStats> stats() async {
    final uid = _uid;
    final db = await database.database;
    final row = (await db.rawQuery(
      '''
      SELECT COUNT(*) AS games, SUM(correct_count) AS correct,
             SUM(question_count) AS total, MAX(best_streak) AS streak,
             MAX(score) AS best
      FROM matches WHERE player_id = ? AND mode != ?
    ''',
      [uid, GameMode.passAndPlay.name],
    )).single;
    final total = row['total'] as int? ?? 0;
    return ProfileStats(
      gamesPlayed: row['games'] as int,
      accuracyPercent: total == 0
          ? 0
          : ((row['correct'] as int) * 100 / total).round(),
      bestStreak: row['streak'] as int? ?? 0,
      bestScore: row['best'] as int? ?? 0,
    );
  }

  Future<List<CategoryAccuracy>> categoryAccuracy() async {
    final uid = _uid;
    final db = await database.database;
    final rows = await db.rawQuery(
      '''
      SELECT a.category, AVG(a.is_correct) * 100 AS percent
      FROM matches m JOIN match_answers a ON a.match_id = m.id
      WHERE m.player_id = ? AND m.mode != ?
      GROUP BY a.category ORDER BY COUNT(*) DESC, a.category LIMIT 6
    ''',
      [uid, GameMode.passAndPlay.name],
    );
    return [
      for (final row in rows)
        CategoryAccuracy(
          row['category'] as String,
          (row['percent'] as num).round(),
        ),
    ];
  }

  Future<List<MatchSummary>> history({int limit = 50}) async {
    final uid = _uid;
    final db = await database.database;
    final rows = await db.query(
      'matches',
      columns: [
        'mode',
        'category',
        'played_at',
        'score',
        'correct_count',
        'question_count',
      ],
      where: 'player_id = ?',
      whereArgs: [uid],
      orderBy: 'played_at DESC, id DESC',
      limit: limit,
    );
    return [
      for (final row in rows)
        MatchSummary(
          mode: GameMode.values.byName(row['mode'] as String),
          category: row['category'] as String,
          date: DateTime.fromMillisecondsSinceEpoch(row['played_at'] as int),
          score: row['score'] as int,
          correctCount: row['correct_count'] as int,
          questionCount: row['question_count'] as int,
        ),
    ];
  }
}
