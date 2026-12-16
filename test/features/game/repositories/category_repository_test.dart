import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/core/network/api_exception.dart';
import 'package:quiz_arena/features/game/repositories/category_repository.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/test_database.dart';
import '../../../helpers/test_dio.dart';

const apiReply = {
  'trivia_categories': [
    {'id': 17, 'name': 'Science & Nature'},
    {'id': 9, 'name': 'General Knowledge'},
    {'id': 10, 'name': 'Entertainment: Books'},
  ],
};

void main() {
  late AppDatabase db;
  late FakeHttpAdapter adapter;
  late CategoryRepository repo;

  setUp(() async {
    db = await openTestDatabase();
    adapter = FakeHttpAdapter();
    repo = CategoryRepository(createTestDio(adapter), db);
  });

  tearDown(() => db.close());

  test('CAT-02 online: returns a sorted list and saves the rows', () async {
    adapter.reply(apiReply);

    final categories = await repo.getCategories();

    expect(categories.map((c) => c.name), [
      'Entertainment: Books',
      'General Knowledge',
      'Science & Nature',
    ]);
    expect(adapter.requests.single.path, '/api_category.php');
    final rows = await (await db.database).query('categories');
    expect(rows, hasLength(3));
  });

  test('CAT-03 offline with saved rows: returns them without an error', () async {
    adapter
      ..reply(apiReply)
      ..fail(DioExceptionType.connectionError);
    await repo.getCategories();

    final categories = await repo.getCategories();

    expect(categories.map((c) => c.id), [10, 9, 17]);
    expect(adapter.requests, hasLength(2));
  });

  test('CAT-04 offline with an empty table: throws noInternet', () async {
    adapter.fail(DioExceptionType.connectionError);

    expect(
          () => repo.getCategories(),
      throwsA(
        isA<ApiException>().having(
              (e) => e.type,
          'type',
          ApiErrorType.noInternet,
        ),
      ),
    );
  });
}