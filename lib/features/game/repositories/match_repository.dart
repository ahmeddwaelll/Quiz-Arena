import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/sync/pending_score.dart';
import '../../../core/utils/ids.dart';
import '../../auth/repositories/auth_repository.dart';
import '../models/game_config.dart';
import '../models/game_result.dart';
import '../models/question.dart';

// Saves finished games on the phone and queues their scores for upload.
class MatchRepository {
  MatchRepository(this._db, this._auth);

  final AppDatabase _db;
  final AuthRepository _auth;

  Future<void> save(GameResult result) async {
    final player = _auth.currentPlayer;
    if (player == null) throw Exception('No player is signed in.');

    final config = result.config;
    final score = _scoreOf(result);
    final db = await _db.database;

    await db.transaction((txn) async {
      await txn.insert('matches', {
        'id': result.id,
        'player_id': player.id,
        'mode': config.mode.name,
        'category': config.category == 'Any category' ? 'Mixed' : config.category,
        'difficulty': config.difficulty == 'any' ? 'Mixed' : config.difficulty,
        'score': score,
        'scores': jsonEncode(result.scores),
        'correct_count': result.correctCount,
        'question_count': result.answers.length,
        'total_seconds': result.totalTime.inSeconds,
        'best_streak': result.bestStreak,
        'is_daily': config.isDaily ? 1 : 0,
        'challenge_id': config.challengeId,
        'pack_id': config.packId,
        'played_at': result.playedAt.millisecondsSinceEpoch,
      });

      for (var i = 0; i < result.answers.length; i++) {
        final answer = result.answers[i];
        await txn.insert('match_answers', {
          'match_id': result.id,
          'position': i,
          'question_text': answer.question.text,
          'category': answer.question.category,
          'difficulty': answer.question.difficulty,
          'options': jsonEncode(answer.question.options),
          'correct_index': answer.question.correctIndex,
          'chosen_index': answer.chosenIndex,
          'is_correct': answer.isCorrect ? 1 : 0,
          'skipped': answer.skipped ? 1 : 0,
          'time_taken_seconds': answer.timeTaken.inSeconds,
          'player_name': answer.playerName,
        });
      }

      // Guests, Pass & Play and custom packs never go to the leaderboards.
      final queue = !player.isGuest &&
          config.mode != GameMode.passAndPlay &&
          config.mode != GameMode.customPack;
      if (!queue) return;

      final sending =
          config.mode == GameMode.challenge && config.challengeId == null;

      await txn.insert(
        'pending_scores',
        PendingScore(
          matchId: result.id,
          playerId: player.id,
          nickname: player.nickname,
          score: score,
          weekId: weekIdFor(result.playedAt),
          uploadScore: true,
          challengeId: config.challengeId,
          sendToId: sending ? config.opponentId : null,
          sendToNickname: sending ? config.opponentName : null,
          createdAt: DateTime.now(),
        ).toMap(),
      );
    });
  }

  // The questions of a saved game, in the order they were played.
  Future<List<Question>> getQuestions(String matchId) async {
    final db = await _db.database;
    final rows = await db.query(
      'match_answers',
      columns: [
        'question_text AS text',
        'options',
        'correct_index AS correctIndex',
        'category',
        'difficulty',
      ],
      where: 'match_id = ?',
      whereArgs: [matchId],
      orderBy: 'position',
    );
    return rows.map(Question.fromMap).toList();
  }

  // Solo, challenge and pack: my score. Pass & Play: the winner's score.
  int _scoreOf(GameResult result) {
    if (result.config.mode != GameMode.passAndPlay) {
      return result.scores['You'] ?? 0;
    }
    var best = 0;
    for (final s in result.scores.values) {
      if (s > best) best = s;
    }
    return best;
  }
}
