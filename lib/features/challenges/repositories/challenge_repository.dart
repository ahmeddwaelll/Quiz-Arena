import 'package:cloud_firestore/cloud_firestore.dart';

import '../../auth/models/player.dart';
import '../../game/models/question.dart';
import '../models/challenge.dart';

/// Friend challenges in Firestore (`challenges/{id}` and its `attempts`).
///
/// Every failure is thrown as an [Exception] with a friendly message.
class ChallengeRepository {
  // Firestore is given from outside, so tests can pass a fake.
  ChallengeRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _challenges =>
      _firestore.collection('challenges');

  /// Challenges sent to [uid], newest first.
  Future<List<Challenge>> received(String uid) => _listWhere('toId', uid);

  /// Challenges [uid] sent, newest first.
  Future<List<Challenge>> sent(String uid) => _listWhere('fromId', uid);

  /// The exact question set of a challenge, in the sender's order.
  Future<List<Question>> getQuestions(String challengeId) {
    return _guard(() async {
      final doc = await _challenges.doc(challengeId).get();
      final data = doc.data();
      if (data == null) throw Exception('This challenge no longer exists.');
      return Challenge.fromFirestore(doc.id, data).questions;
    });
  }

  /// Creates the challenge. If [id] already exists (a retry of the same
  /// upload), nothing is changed, so a friend's score is never reset.
  Future<void> create({
    required String id,
    required Player from,
    required String toId,
    required String toNickname,
    required String category,
    required String difficulty,
    required List<Question> questions,
    required int fromScore,
  }) {
    final challenge = Challenge(
      id: id,
      fromId: from.id,
      fromNickname: from.nickname,
      toId: toId,
      toNickname: toNickname,
      category: category,
      difficulty: difficulty,
      questions: questions,
      fromScore: fromScore,
      createdAt: DateTime.now(),
    );
    return _guard(() {
      return _firestore.runTransaction((tx) async {
        final ref = _challenges.doc(id);
        if ((await tx.get(ref)).exists) return;
        tx.set(ref, {
          ...challenge.toFirestore(),
          'createdAt': FieldValue.serverTimestamp(),
          'completedAt': null,
        });
      });
    });
  }

  /// Records [uid]'s finished game for a challenge. Only the first attempt
  /// counts (conflict 2):
  /// - no attempt yet → saved, challenge gets [score] → true
  /// - same [matchId] already saved (our own retry) → true, nothing changes
  /// - another match already saved → false, nothing changes
  Future<bool> submitAttempt({
    required String challengeId,
    required String uid,
    required String matchId,
    required int score,
  }) {
    return _guard(() {
      return _firestore.runTransaction((tx) async {
        final challengeRef = _challenges.doc(challengeId);
        final attemptRef = challengeRef.collection('attempts').doc(uid);
        final attempt = await tx.get(attemptRef);
        if (attempt.exists) return attempt.data()!['matchId'] == matchId;

        tx.set(attemptRef, {
          'matchId': matchId,
          'score': score,
          'finishedAt': FieldValue.serverTimestamp(),
        });
        tx.update(challengeRef, {
          'toScore': score,
          'completedAt': FieldValue.serverTimestamp(),
        });
        return true;
      });
    });
  }

  // Rule 8: filter with where, sort in Dart (no composite index needed).
  Future<List<Challenge>> _listWhere(String field, String uid) {
    return _guard(() async {
      final snapshot = await _challenges.where(field, isEqualTo: uid).get();
      return snapshot.docs
          .map((doc) => Challenge.fromFirestore(doc.id, doc.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      throw Exception(
        e.code == 'unavailable'
            ? 'No internet connection.'
            : 'Something went wrong. Please try again.',
      );
    }
  }
}
