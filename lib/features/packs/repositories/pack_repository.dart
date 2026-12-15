import 'dart:convert';
import 'dart:math';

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

/// Custom packs: stored in SQLite on the phone, shared through Firestore
/// (`shared_packs/{shareCode}`).
class PackRepository {
  PackRepository(this._db, this._firestore, this._auth, this._players);

  final AppDatabase _db;
  final FirebaseFirestore _firestore;
  final AuthRepository _auth;
  final PlayerRepository _players;

  Future<List<QuestionPack>> myPacks() => _packs('is_mine = ?', [1]);

  Future<List<QuestionPack>> sharedPacks() => _packs('is_mine = ?', [0]);

  Future<List<QuestionPack>> _packs(String where, List<Object?> args) async {
    final db = await _db.database;
    final rows = await db.rawQuery('''
      SELECT p.*,
        (SELECT COUNT(*) FROM pack_questions q WHERE q.pack_id = p.id)
          AS question_count
      FROM question_packs p
      WHERE $where
      ORDER BY updated_at DESC
      ''', args);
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
    checkQuestions(questions);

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

  /// Throws [PackException] for the first incomplete question.
  static void checkQuestions(List<Question> questions) {
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      if (!isCompleteQuestion(q.text, q.options, q.correctIndex)) {
        throw PackException(
          'Question ${i + 1} needs text, 4 different answers '
          'and a correct answer',
        );
      }
    }
  }

  /// Its questions are deleted too (ON DELETE CASCADE).
  Future<void> deletePack(String packId) async {
    final db = await _db.database;
    await db.delete('question_packs', where: 'id = ?', whereArgs: [packId]);
  }

  CollectionReference<Map<String, dynamic>> get _shared =>
      _firestore.collection('shared_packs');

  /// Shares my pack with friends by nickname and returns its share code.
  /// Sharing again keeps the code and adds the new friends.
  Future<String> share(String packId, List<String> friendNicknames) async {
    final me = _auth.currentPlayer;
    if (me == null || me.isGuest) {
      throw const PackException('Create an account to share packs');
    }

    final friendIds = <String>[];
    for (final nickname in friendNicknames) {
      final friend = await _players.findByNickname(nickname);
      if (friend == null) {
        throw PackException("No player called '${nickname.trim()}'");
      }
      friendIds.add(friend.id);
    }

    final pack = (await _packs('id = ?', [packId])).single;
    final questions = await getQuestions(packId);
    final data = {
      'name': pack.name,
      'description': pack.description,
      'category': pack.category,
      'authorId': me.id,
      'authorNickname': me.nickname,
      'questions': [
        for (final q in questions)
          {
            'text': q.text,
            'options': q.options,
            'correctIndex': q.correctIndex,
          },
      ],
      'sharedWith': FieldValue.arrayUnion(friendIds),
    };

    var code = pack.shareCode ?? _newCode();
    // 5 tries is plenty: there are about a million possible codes.
    for (var attempt = 0; attempt < 5; attempt++) {
      final ref = _shared.doc(code);
      final ok = await _firestore.runTransaction((txn) async {
        final existing = await txn.get(ref);
        // Someone else's pack already has this code: try another one.
        if (existing.exists && existing.data()!['authorId'] != me.id) {
          return false;
        }
        if (existing.exists) {
          txn.update(ref, data); // arrayUnion adds the new friends
        } else {
          txn.set(ref, {...data, 'createdAt': FieldValue.serverTimestamp()});
        }
        return true;
      });
      if (ok) {
        final db = await _db.database;
        await db.update(
          'question_packs',
          {'share_code': code},
          where: 'id = ?',
          whereArgs: [packId],
        );
        return code;
      }
      code = _newCode();
    }
    throw const PackException('Could not make a share code, try again');
  }

  /// Saves the pack with this code on my phone (Shared tab).
  /// Importing the same code twice keeps one copy.
  Future<QuestionPack> importByCode(String code) async {
    final normalised = code.trim().toUpperCase();
    if (normalised.isEmpty) throw const PackException('No pack with this code');
    final doc = await _shared.doc(normalised).get();
    if (!doc.exists) throw const PackException('No pack with this code');
    // My own pack is already in "My packs" with this code.
    if (doc.data()!['authorId'] == _auth.currentPlayer?.id) {
      throw const PackException('This is your own pack');
    }
    return _saveShared(normalised, doc.data()!);
  }

  /// Pulls every pack friends shared with me.
  Future<void> refreshShared() async {
    final me = _auth.currentPlayer;
    if (me == null) return;
    final docs = await _shared.where('sharedWith', arrayContains: me.id).get();
    for (final doc in docs.docs) {
      // Shared with myself: it's already in "My packs".
      if (doc.data()['authorId'] == me.id) continue;
      await _saveShared(doc.id, doc.data());
    }
  }

  // The share code is also the local id, so a pack is never saved twice.
  Future<QuestionPack> _saveShared(String code, Map<String, dynamic> data) {
    final category = data['category'] as String;
    final createdAt = data['createdAt'];
    final questions = [
      for (final q in data['questions'] as List)
        Question(
          text: q['text'] as String,
          options: List<String>.from(q['options'] as List),
          correctIndex: q['correctIndex'] as int,
          category: category,
          difficulty: 'custom',
        ),
    ];
    final pack = QuestionPack(
      id: code,
      name: data['name'] as String,
      description: data['description'] as String? ?? '',
      category: category,
      questionCount: questions.length,
      authorId: data['authorId'] as String,
      author: data['authorNickname'] as String,
      isMine: false,
      shareCode: code,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return savePack(pack, questions);
  }

  // 'QA-' + 4 characters without 0/O/1/I, which are easy to mix up.
  static String _newCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    return 'QA-${List.generate(4, (_) => chars[random.nextInt(chars.length)]).join()}';
  }
}
