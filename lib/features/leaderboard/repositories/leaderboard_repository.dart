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

  Future<bool> uploadScore(PendingScore score) async {
    // Both true (counted) and false (duplicate) allow sync to delete the row.
    // Until M6 implements the transaction, keep the score queued for retry.
    throw Exception('Score uploads are temporarily unavailable.');
  }
}
