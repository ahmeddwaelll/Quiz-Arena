import 'dart:math' show max;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/sync/pending_score.dart';
import '../models/leaderboard_entry.dart';

class LeaderboardRepository {
  LeaderboardRepository(this.firestore);

  final FirebaseFirestore firestore;

  CollectionReference<Map<String, dynamic>> get _global =>
      firestore.collection('leaderboard_global');

  CollectionReference<Map<String, dynamic>> _weekly(String weekId) => firestore
      .collection('leaderboard_weekly')
      .doc(weekId)
      .collection('entries');

  // Use the same source as the rank count so offline reads can show Retry.
  static const _server = GetOptions(source: Source.server);

  Future<List<LeaderboardEntry>> topGlobal({int limit = 20}) =>
      _top(_global, 'totalScore', limit);

  Future<List<LeaderboardEntry>> topWeekly(String weekId, {int limit = 20}) =>
      _top(_weekly(weekId), 'bestScore', limit);

  Future<LeaderboardEntry?> myGlobal(String uid) =>
      _personalRank(_global, 'totalScore', uid);

  Future<LeaderboardEntry?> myWeekly(String uid, String weekId) =>
      _personalRank(_weekly(weekId), 'bestScore', uid);

  Future<List<LeaderboardEntry>> _top(
    CollectionReference<Map<String, dynamic>> board,
    String scoreField,
    int limit,
  ) async {
    if (limit <= 0) return const [];
    final result = await board
        .orderBy(scoreField, descending: true)
        .limit(limit)
        .get(_server);
    return [
      for (final (index, doc) in result.docs.indexed)
        _entry(doc, scoreField, index + 1),
    ];
  }

  Future<LeaderboardEntry?> _personalRank(
    CollectionReference<Map<String, dynamic>> board,
    String scoreField,
    String uid,
  ) async {
    final player = await board.doc(uid).get(_server);
    if (!player.exists) return null;

    // Tied players share a personal rank, even outside the visible top 20.
    final higher = await board
        .where(scoreField, isGreaterThan: player.get(scoreField))
        .count()
        .get();
    return _entry(player, scoreField, higher.count! + 1, isCurrentUser: true);
  }

  LeaderboardEntry _entry(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String scoreField,
    int rank, {
    bool isCurrentUser = false,
  }) => LeaderboardEntry(
    uid: doc.id,
    rank: rank,
    nickname: doc.get('nickname') as String,
    score: doc.get(scoreField) as int,
    gamesPlayed: doc.get('gamesPlayed') as int,
    isCurrentUser: isCurrentUser,
  );

  /// Returns false for an already counted match. Errors propagate so sync
  /// can keep the pending row and retry it later.
  Future<bool> uploadScore(PendingScore score) async {
    if (!score.uploadScore) {
      throw ArgumentError('This match is not eligible for the leaderboard.');
    }

    final match = firestore.collection('scores').doc(score.matchId);
    final global = _global.doc(score.playerId);
    // Offline games belong to the week they were played.
    final weekly = _weekly(score.weekId).doc(score.playerId);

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
