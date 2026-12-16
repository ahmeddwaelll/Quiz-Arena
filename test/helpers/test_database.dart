import 'package:quiz_arena/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A fresh, empty in-memory database with the app's real tables.
///
/// ```dart
/// late AppDatabase db;
/// setUp(() async => db = await openTestDatabase());
/// tearDown(() => db.close());
/// ```
/// Runs on the computer (no phone, no encryption key needed).
/// Windows: if it fails with "Failed to load dynamic library 'sqlite3.dll'",
/// put sqlite3.dll from sqlite.org next to the project or in your PATH.
Future<AppDatabase> openTestDatabase() async {
  sqfliteFfiInit();
  final db = AppDatabase(
    opener: () => databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: AppDatabase.onConfigure,
        onCreate: AppDatabase.onCreate,
        // Otherwise every test would share the same in-memory database.
        singleInstance: false,
      ),
    ),
  );
  await db.database; // opens it and creates the tables now
  return db;
}
