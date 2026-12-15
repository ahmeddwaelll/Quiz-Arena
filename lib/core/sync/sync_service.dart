import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../features/auth/repositories/auth_repository.dart';
import '../../features/challenges/repositories/challenge_repository.dart';
import '../../features/game/repositories/match_repository.dart';
import '../../features/leaderboard/repositories/leaderboard_repository.dart';
import '../database/app_database.dart';
import 'connectivity_service.dart';
import 'pending_score.dart';

/// Uploads the offline queue (`pending_scores`) when the phone is online:
/// challenge attempts, new challenges and leaderboard scores.
///
/// Every upload is safe to repeat (the server checks the match id), so a
/// row that failed halfway is simply tried again later without counting
/// anything twice.
class SyncService {
  SyncService(
    this._db,
    this._connectivity,
    this._leaderboard,
    this._challenges,
    this._matches,
    this._auth,
  );

  final AppDatabase _db;
  final ConnectivityService _connectivity;
  final LeaderboardRepository _leaderboard;
  final ChallengeRepository _challenges;
  final MatchRepository _matches;
  final AuthRepository _auth;

  StreamSubscription<bool>? _subscription;
  Future<void>? _running;

  /// Syncs now, then every time the connection comes back.
  void start() {
    unawaited(syncNow());
    _subscription = _connectivity.onlineChanges
        .where((online) => online)
        .listen((_) => syncNow());
  }

  /// Safe to call any time: while a sync runs, callers share that one.
  Future<void> syncNow() =>
      _running ??= _sync().whenComplete(() => _running = null);

  Future<void> _sync() async {
    final me = _auth.currentPlayer;
    if (me == null) return;

    final db = await _db.database;
    // Only my rows: the server only accepts uploads for the signed-in uid.
    final rows = await db.query(
      'pending_scores',
      where: 'player_id = ?',
      whereArgs: [me.id],
      orderBy: 'created_at',
    );

    for (final row in rows.map(PendingScore.fromMap)) {
      try {
        var counts = true;
        if (row.challengeId != null) {
          counts = await _challenges.submitAttempt(
            challengeId: row.challengeId!,
            uid: row.playerId,
            matchId: row.matchId,
            score: row.score,
          );
        }
        if (row.sendToId != null) {
          final match = (await db.query(
            'matches',
            columns: ['category', 'difficulty'],
            where: 'id = ?',
            whereArgs: [row.matchId],
          )).single;
          await _challenges.create(
            id: row.matchId,
            from: me,
            toId: row.sendToId!,
            toNickname: row.sendToNickname ?? '',
            category: match['category'] as String,
            difficulty: match['difficulty'] as String,
            questions: await _matches.getQuestions(row.matchId),
            fromScore: row.score,
          );
        }
        // A challenge attempt that didn't count doesn't go on the board.
        if (row.uploadScore && counts) await _leaderboard.uploadScore(row);

        await db.delete('pending_scores', where: 'id = ?', whereArgs: [row.id]);
      } catch (error) {
        await db.rawUpdate(
          'UPDATE pending_scores SET attempts = attempts + 1, last_error = ? '
          'WHERE id = ?',
          [_message(error), row.id],
        );
        // Offline: the next rows would fail the same way.
        if (_isNetworkError(error)) break;
        debugPrint('Sync: row ${row.matchId} failed: $error');
      }
    }
  }

  Future<int> pendingCount() async {
    final db = await _db.database;
    final me = _auth.currentPlayer;
    if (me == null) return 0;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS n FROM pending_scores WHERE player_id = ?',
      [me.id],
    );
    return result.first['n'] as int;
  }

  void dispose() => _subscription?.cancel();

  static String _message(Object error) =>
      error.toString().replaceFirst('Exception: ', '');

  // The repositories turn Firebase's "unavailable" into this message.
  static bool _isNetworkError(Object error) =>
      (error is FirebaseException &&
          (error.code == 'unavailable' || error.code == 'deadline-exceeded')) ||
      error.toString().contains('No internet connection');
}
