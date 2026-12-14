import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/ids.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../auth/repositories/player_repository.dart';
import '../../game/models/question.dart';
import '../models/question_pack.dart';

/// A problem the user should see, e.g. "Question 2 is incomplete".
class PackException implements Exception {
  const PackException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Custom packs: stored in SQLite on the phone.
/// Sharing through Firestore uses [firestore] and [players].
class PackRepository {
  PackRepository(this._db, this.firestore, this._auth, this.players);

  final AppDatabase _db;
  final AuthRepository _auth;
  final FirebaseFirestore firestore;
  final PlayerRepository players;

  Future<List<QuestionPack>> myPacks() => _packs(mine: true);

  Future<List<QuestionPack>> sharedPacks() => _packs(mine: false);

  Future<List<QuestionPack>> _packs({required bool mine}) async {
    final db = await _db.database;
    final rows = await db.rawQuery(
      '''
      SELECT p.*,
        (SELECT COUNT(*) FROM pack_questions q WHERE q.pack_id = p.id)
          AS question_count
      FROM question_packs p
      WHERE is_mine = ?
      ORDER BY updated_at DESC
      ''',
      [mine ? 1 : 0],
    );
    return rows.map(QuestionPack.fromMap).toList();
  }

  /// The pack's questions in order, ready to play.
  Future<List<Question>> getQuestions(String packId) async {
    final db = await _db.database;
    final rows = await db.rawQuery(
      '''
      SELECT q.text, q.options, q.correct_index, p.category
      FROM pack_questions q JOIN question_packs p ON p.id = q.pack_id
      WHERE q.pack_id = ?
      ORDER BY q.position
      ''',
      [packId],
    );
    return [
      for (final row in rows)
        Question(
          text: row['text'] as String,
          options: List<String>.from(jsonDecode(row['options'] as String)),
          correctIndex: row['correct_index'] as int,
          category: row['category'] as String,
          difficulty: 'custom',
        ),
    ];
  }

  /// Inserts a new pack (empty [QuestionPack.id]) or updates an existing
  /// one, replacing all its questions. Throws [PackException] when a
  /// question is incomplete; then nothing is saved.
  Future<QuestionPack> savePack(
    QuestionPack pack,
    List<Question> questions,
  ) async {
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      if (!isCompleteQuestion(q.text, q.options, q.correctIndex)) {
        throw PackException(
          'Question ${i + 1} needs text, 4 different answers '
          'and a correct answer',
        );
      }
    }

    final now = DateTime.now();
    final isNew = pack.id.isEmpty;
    final player = _auth.currentPlayer;
    final saved = pack.copyWith(
      id: isNew ? newId() : null,
      // A new pack of mine belongs to whoever is signed in.
      authorId: isNew && pack.isMine ? player?.id : null,
      author: isNew && pack.isMine ? player?.nickname : null,
      createdAt: isNew ? now : null,
      updatedAt: now,
      questionCount: questions.length,
    );

    final db = await _db.database;
    await db.transaction((txn) async {
      final row = saved.toMap();
      final updated = await txn.update(
        'question_packs',
        row,
        where: 'id = ?',
        whereArgs: [saved.id],
      );
      if (updated == 0) await txn.insert('question_packs', row);

      await txn.delete(
        'pack_questions',
        where: 'pack_id = ?',
        whereArgs: [saved.id],
      );
      for (var i = 0; i < questions.length; i++) {
        await txn.insert('pack_questions', {
          'pack_id': saved.id,
          'position': i,
          'text': questions[i].text.trim(),
          'options': jsonEncode([
            for (final o in questions[i].options) o.trim(),
          ]),
          'correct_index': questions[i].correctIndex,
        });
      }
    });
    return saved;
  }

  /// Its questions are deleted too (ON DELETE CASCADE).
  Future<void> deletePack(String packId) async {
    final db = await _db.database;
    await db.delete('question_packs', where: 'id = ?', whereArgs: [packId]);
  }
}
