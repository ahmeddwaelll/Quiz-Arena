import 'package:quiz_arena/features/game/models/category.dart';
import 'package:quiz_arena/features/game/repositories/category_repository.dart';

/// Gives [categories] (or throws [error]) with no network and no database.
/// Set [pending] to hold the answer until a Completer finishes, e.g. to see
/// the loading state.
///
/// ```dart
/// final categories = FakeCategoryRepository(
///   categories: const [Category(id: 9, name: 'General Knowledge')],
/// );
/// ```
class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository({this.categories = const [], this.error});

  List<Category> categories;
  Object? error;
  Future<List<Category>>? pending;

  @override
  Future<List<Category>> getCategories() async {
    final wait = pending;
    if (wait != null) return wait;
    final failure = error;
    if (failure != null) throw failure;
    return categories;
  }
}