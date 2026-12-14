import 'package:cloud_firestore/cloud_firestore.dart';

import '../../game/models/question.dart';

/// A challenge as seen by ONE player.
enum ChallengeStatus { newChallenge, waiting, won, lost, draw }

/// The result of a challenge, from one player's side.
enum ChallengeOutcome { win, loss, draw }

/// Compares my score with the other player's score.
ChallengeOutcome compareScores(int mine, int theirs) {
  if (mine > theirs) return ChallengeOutcome.win;
  if (mine < theirs) return ChallengeOutcome.loss;
  return ChallengeOutcome.draw;
}

/// A friend challenge: both players answer the exact same [questions].
/// Stored in Firestore at `challenges/{id}`.
class Challenge {
  const Challenge({
    required this.id,
    required this.fromId,
    required this.fromNickname,
    required this.toId,
    required this.toNickname,
    required this.category,
    required this.difficulty,
    required this.questions,
    required this.fromScore,
    this.toScore,
    required this.createdAt,
  });

  /// The sender's match id.
  final String id;
  final String fromId;
  final String fromNickname;
  final String toId;
  final String toNickname;
  final String category;
  final String difficulty;
  final List<Question> questions;
  final int fromScore;

  /// Null until the friend plays.
  final int? toScore;
  final DateTime createdAt;

  int get questionCount => questions.length;
  bool get isCompleted => toScore != null;

  /// How the challenge looks for the player [uid].
  ChallengeStatus statusFor(String uid) {
    final iAmSender = uid == fromId;
    final theirScore = toScore;
    if (theirScore == null) {
      return iAmSender ? ChallengeStatus.waiting : ChallengeStatus.newChallenge;
    }
    final mine = iAmSender ? fromScore : theirScore;
    final theirs = iAmSender ? theirScore : fromScore;
    return switch (compareScores(mine, theirs)) {
      ChallengeOutcome.win => ChallengeStatus.won,
      ChallengeOutcome.loss => ChallengeStatus.lost,
      ChallengeOutcome.draw => ChallengeStatus.draw,
    };
  }

  factory Challenge.fromFirestore(String id, Map<String, dynamic> data) {
    return Challenge(
      id: id,
      fromId: data['fromId'] as String,
      fromNickname: data['fromNickname'] as String,
      toId: data['toId'] as String,
      toNickname: data['toNickname'] as String,
      category: data['category'] as String,
      difficulty: data['difficulty'] as String,
      questions: (data['questions'] as List)
          .map((q) => Question.fromMap(Map<String, Object?>.from(q as Map)))
          .toList(),
      fromScore: data['fromScore'] as int,
      toScore: data['toScore'] as int?,
      // A just-written serverTimestamp reads as null until the server sets it.
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fromId': fromId,
      'fromNickname': fromNickname,
      'toId': toId,
      'toNickname': toNickname,
      'category': category,
      'difficulty': difficulty,
      'questions': questions.map((q) => q.toMap()).toList(),
      'fromScore': fromScore,
      'toScore': toScore,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
