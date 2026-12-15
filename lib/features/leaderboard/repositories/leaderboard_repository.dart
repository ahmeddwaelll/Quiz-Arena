import 'dart:math' show max;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/sync/pending_score.dart';
import '../models/leaderboard_entry.dart';

class LeaderboardRepository {
  LeaderboardRepository(this.firestore);

  final FirebaseFirestore firestore;

  // M7 replaces these empty results with Firestore reads.
  Future<List<LeaderboardEntry>> topGlobal({int limit = 20}) async => const [];

  Future<List<LeaderboardEntry>> topWeekly(
    String weekId, {
    int limit = 20,
  }) async => const [];

  Future<LeaderboardEntry?> myGlobal(String uid) async => null;

  Future<LeaderboardEntry?> myWeekly(String uid, String weekId) async => null;

  /// Returns false for an already counted match. Errors propagate so sync
  /// can keep the pending row and retry it later.
  Future<bool> uploadScore(PendingScore score) async {
    if (!score.uploadScore) {
      throw ArgumentError('This match is not eligible for the leaderboard.');
    }

    final match = firestore.collection('scores').doc(score.matchId);
    final global = firestore
        .collection('leaderboard_global')
        .doc(score.playerId);
    // Offline games belong to the week they were played.
    final weekly = firestore
        .collection('leaderboard_weekly')
        .doc(score.weekId)
        .collection('entries')
        .doc(score.playerId);

    return firestore.runTransaction<bool>((transaction) async {
      if ((await transaction.get(match)).exists) return false;

      final totals = (await transaction.get(global)).data();
      final week = (await transaction.get(weekly)).data();
      final timestamp = FieldValue.serverTimestamp();

      transaction.set(match, {
        'uid': score.playerId,
        'nickname': score.nickname,
        'score': score.score,
        'weekId': score.weekId,
        'createdAt': timestamp,
      });
      transaction.set(global, {
        'nickname': score.nickname,
        'totalScore': (totals?['totalScore'] as int? ?? 0) + score.score,
        'gamesPlayed': (totals?['gamesPlayed'] as int? ?? 0) + 1,
        'updatedAt': timestamp,
      });
      transaction.set(weekly, {
        'nickname': score.nickname,
        'bestScore': max(
          week?['bestScore'] as int? ?? score.score,
          score.score,
        ),
        'gamesPlayed': (week?['gamesPlayed'] as int? ?? 0) + 1,
        'updatedAt': timestamp,
      });
      return true;
    });
  }
}
