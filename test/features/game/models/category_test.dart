import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/game/models/category.dart';

void main() {
  test('CAT-01 fromJson reads id and name', () {
    final category = Category.fromJson({'id': 9, 'name': 'General Knowledge'});

    expect(category.id, 9);
    expect(category.name, 'General Knowledge');
  });
}