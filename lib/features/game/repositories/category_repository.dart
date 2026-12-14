import 'package:dio/dio.dart';

import '../../../core/database/app_database.dart';
import '../../../core/network/api_exception.dart';
import '../models/category.dart';

class CategoryRepository {
  CategoryRepository(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  Future<List<Category>> getCategories() async {
    final List<Category> categories;
    try {
      final response = await _dio.get('/api_category.php');
      categories = [
        for (final item in response.data['trivia_categories'] as List)
          Category.fromJson(item as Map<String, dynamic>),
      ]..sort((a, b) => a.name.compareTo(b.name));
    } catch (e) {
      final error = ApiException.from(e);
      if (!error.isOffline) throw error;
      final saved = await _saved();
      if (saved.isEmpty) throw error;
      return saved;
    }
    await _save(categories);
    return categories;
  }

  Future<void> _save(List<Category> categories) async {
    final db = await _db.database;
    final batch = db.batch();
    for (final category in categories) {
      batch.rawInsert(
        'INSERT INTO categories (id, name) VALUES (?, ?) '
            'ON CONFLICT(id) DO UPDATE SET name = excluded.name',
        [category.id, category.name],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Category>> _saved() async {
    final db = await _db.database;
    final rows = await db.query('categories', orderBy: 'name');
    return [
      for (final row in rows)
        Category(id: row['id'] as int, name: row['name'] as String),
    ];
  }
}