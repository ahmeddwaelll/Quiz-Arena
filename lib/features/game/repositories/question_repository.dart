import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/api_exception.dart';
import '../../challenges/repositories/challenge_repository.dart';
import '../../packs/repositories/pack_repository.dart';
import '../models/game_config.dart';
import '../models/question.dart';


class QuestionRepository {
  QuestionRepository(this._dio, this._db, this._challenges, this._packs);

  final Dio _dio;
  final AppDatabase _db;
  final ChallengeRepository _challenges;
  final PackRepository _packs;

  static const minQuestions = 5;

  Future<List<Question>> loadQuestions(GameConfig config) async {
    if (config.challengeId != null) {
      return _challenges.getQuestions(config.challengeId!);
    }
    if (config.packId != null) {
      return _packs.getQuestions(config.packId!);
    }

    try {
      return await _fromApi(config);
    } catch (e) {
      final error = ApiException.from(e);
      if (error.isOffline) return _fromCache(config);
      throw error;
    }
  }

  Future<List<Question>> _fromApi(GameConfig config) async {
    final response = await _dio.get('/api.php', queryParameters: {
      'amount': config.questionCount,
      'type': 'multiple', //eliminate true/false questions
      'encode': 'url3986',
      if (config.categoryId != null) 'category': config.categoryId,
      if (config.difficulty != 'any') 'difficulty': config.difficulty,
    });

    final results = response.data['results'] as List;
    final questions = results
        .cast<Map<String, dynamic>>()
        .where((json) => json['type'] == 'multiple') // eliminate true/false questions (double check)
        .map(Question.fromApiJson)
        .toList();

    await _saveToCache(questions, config.categoryId);
    return questions;
  }

  Future<void> _saveToCache(List<Question> questions, int? categoryId) async {
    final db = await _db.database;
    final batch = db.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final question in questions) {
      batch.insert(
        'cached_questions',
        {
          'category_id': categoryId,
          'category': question.category,
          'difficulty': question.difficulty,
          'text': question.text,
          'options': jsonEncode(question.options),
          'correct_index': question.correctIndex,
          'used': 1,
          'fetched_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      batch.update(
        'cached_questions',
        {'used': 1},
        where: 'text = ?',
        whereArgs: [question.text],
      );
    }
    await batch.commit(noResult: true);
  }

  // The no-repeat rule: unused questions first. Only when every question
  // of this category has been used, they all become unused again.
  Future<List<Question>> _fromCache(GameConfig config) async {
    final filter = <String>[];
    final args = <Object?>[];
    if (config.categoryId != null) {
      filter.add('category_id = ?');
      args.add(config.categoryId);
    }
    if (config.difficulty != 'any') {
      filter.add('difficulty = ?');
      args.add(config.difficulty);
    }

    final db = await _db.database;
    return db.transaction((txn) async {
      final want = config.questionCount;
      final picked = await _pickUnused(txn, filter, args, [], want);

      if (picked.length < want) {
        final ids = picked.map((row) => row['id'] as int).toList();
        await txn.update(
          'cached_questions',
          {'used': 0},
          where: _where([...filter, if (ids.isNotEmpty) _notIn(ids)]),
          whereArgs: [...args, ...ids],
        );
        picked.addAll(
          await _pickUnused(txn, filter, args, ids, want - picked.length),
        );
      }

      if (picked.length < minQuestions) {
        throw const ApiException(
          ApiErrorType.noInternet,
          "You're offline and there aren't enough saved questions for this "
          'category. Play online once to download some.',
        );
      }

      final pickedIds = picked.map((row) => row['id'] as int).toList();
      await txn.update(
        'cached_questions',
        {'used': 1},
        where: 'id IN (${_marks(pickedIds.length)})',
        whereArgs: pickedIds,
      );

      return picked.map(Question.fromMap).toList();
    });
  }

  Future<List<Map<String, Object?>>> _pickUnused(
    Transaction txn,
    List<String> filter,
    List<Object?> args,
    List<int> skipIds,
    int limit,
  ) async {
    final rows = await txn.query(
      'cached_questions',
      columns: [
        'id',
        'text',
        'options',
        'correct_index AS correctIndex',
        'category',
        'difficulty',
      ],
      where: _where([
        ...filter,
        'used = 0',
        if (skipIds.isNotEmpty) _notIn(skipIds),
      ]),
      whereArgs: [...args, ...skipIds],
      orderBy: 'RANDOM()',
      limit: limit,
    );
    return [...rows];
  }

  String? _where(List<String> parts) => parts.isEmpty ? null : parts.join(' AND ');

  String _notIn(List<int> ids) => 'id NOT IN (${_marks(ids.length)})';

  String _marks(int count) => List.filled(count, '?').join(', ');
}
