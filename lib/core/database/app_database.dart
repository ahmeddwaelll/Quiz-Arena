import 'package:path/path.dart' as path;
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'database_key.dart';

class AppDatabase {
  AppDatabase({Future<Database> Function()? opener})
    : _opener = opener ?? _open;

  final Future<Database> Function() _opener;
  Future<Database>? _connection;
  Future<void>? _closing;

  Future<Database> get database async {
    while (_closing != null) {
      await _closing;
    }
    return _connection ??= _connect();
  }

  Future<Database> _connect() async {
    try {
      return await Future.sync(_opener);
    } catch (_) {
      _connection = null;
      rethrow;
    }
  }

  Future<void> close() {
    final connection = _connection;
    if (connection == null) return _closing ?? Future.value();
    _connection = null;
    return _closing = connection.then((db) => db.close()).whenComplete(() {
      _closing = null;
    });
  }

  static Future<Database> _open() async {
    final file = path.join(await getDatabasesPath(), 'quiz_arena.db');
    final exists = await databaseExists(file);
    final key = await DatabaseKey().read(allowCreation: !exists);

    // Validate an existing file before giving SQLCipher write access.
    if (exists) {
      final check = await openDatabase(
        file,
        password: key,
        readOnly: true,
        singleInstance: false,
      );
      try {
        await check.getVersion();
      } finally {
        await check.close();
      }
    }
    return openDatabase(
      file,
      password: key,
      version: 1,
      onConfigure: onConfigure,
      onCreate: onCreate,
    );
  }

  static Future<void> onConfigure(Database db) =>
      db.execute('PRAGMA foreign_keys = ON');

  static Future<void> onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE players (
        id          TEXT PRIMARY KEY,
        nickname    TEXT NOT NULL,
        email       TEXT,
        is_guest    INTEGER NOT NULL DEFAULT 0,
        created_at  INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE categories (
        id    INTEGER PRIMARY KEY,
        name  TEXT NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE cached_questions (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id    INTEGER REFERENCES categories(id),
        category       TEXT NOT NULL,
        difficulty     TEXT NOT NULL,
        text           TEXT NOT NULL UNIQUE,
        options        TEXT NOT NULL,
        correct_index  INTEGER NOT NULL,
        used           INTEGER NOT NULL DEFAULT 0,
        fetched_at     INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE INDEX idx_cached_questions_pick ON cached_questions(category_id, difficulty, used)
    ''');
    batch.execute('''
      CREATE TABLE question_packs (
        id               TEXT PRIMARY KEY,
        name             TEXT NOT NULL,
        description      TEXT NOT NULL DEFAULT '',
        category         TEXT NOT NULL,
        author_id        TEXT NOT NULL,
        author_nickname  TEXT NOT NULL,
        is_mine          INTEGER NOT NULL,
        share_code       TEXT UNIQUE,
        created_at       INTEGER NOT NULL,
        updated_at       INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE TABLE pack_questions (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        pack_id        TEXT NOT NULL REFERENCES question_packs(id) ON DELETE CASCADE,
        position       INTEGER NOT NULL,
        text           TEXT NOT NULL,
        options        TEXT NOT NULL,
        correct_index  INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE INDEX idx_pack_questions_pack ON pack_questions(pack_id, position)
    ''');
    batch.execute('''
      CREATE TABLE matches (
        id              TEXT PRIMARY KEY,
        player_id       TEXT NOT NULL REFERENCES players(id),
        mode            TEXT NOT NULL,
        category        TEXT NOT NULL,
        difficulty      TEXT NOT NULL,
        score           INTEGER NOT NULL,
        scores          TEXT NOT NULL,
        correct_count   INTEGER NOT NULL,
        question_count  INTEGER NOT NULL,
        total_seconds   INTEGER NOT NULL,
        best_streak     INTEGER NOT NULL,
        is_daily        INTEGER NOT NULL DEFAULT 0,
        challenge_id    TEXT,
        pack_id         TEXT,
        played_at       INTEGER NOT NULL
      )
    ''');
    batch.execute('''
      CREATE INDEX idx_matches_player_time ON matches(player_id, played_at)
    ''');
    batch.execute('''
      CREATE TABLE match_answers (
        id                  INTEGER PRIMARY KEY AUTOINCREMENT,
        match_id            TEXT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
        position            INTEGER NOT NULL,
        question_text       TEXT NOT NULL,
        category            TEXT NOT NULL,
        difficulty          TEXT NOT NULL,
        options             TEXT NOT NULL,
        correct_index       INTEGER NOT NULL,
        chosen_index        INTEGER,
        is_correct          INTEGER NOT NULL,
        skipped             INTEGER NOT NULL DEFAULT 0,
        time_taken_seconds  INTEGER NOT NULL,
        player_name         TEXT
      )
    ''');
    batch.execute('''
      CREATE INDEX idx_match_answers_match ON match_answers(match_id, position)
    ''');
    batch.execute('''
      CREATE INDEX idx_match_answers_category ON match_answers(category)
    ''');
    batch.execute('''
      CREATE TABLE pending_scores (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        match_id          TEXT NOT NULL UNIQUE REFERENCES matches(id) ON DELETE CASCADE,
        player_id         TEXT NOT NULL,
        nickname          TEXT NOT NULL,
        score             INTEGER NOT NULL,
        week_id           TEXT NOT NULL,
        upload_score      INTEGER NOT NULL,
        challenge_id      TEXT,
        send_to_id        TEXT,
        send_to_nickname  TEXT,
        created_at        INTEGER NOT NULL,
        attempts          INTEGER NOT NULL DEFAULT 0,
        last_error        TEXT
      )
    ''');
    await batch.commit(noResult: true);
  }
}
