import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class KeyStore {
  Future<String?> read();
  Future<void> write(String value);
}

class _DeviceKeyStore implements KeyStore {
  // Keep these identifiers stable across releases and Android backup rules.
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      storageNamespace: 'quiz_arena_db',
      resetOnError: false,
      migrateWithBackup: true,
    ),
  );
  static const _name = 'database_key_v1';

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String value) => _storage.write(key: _name, value: value);
}

class DatabaseKey {
  factory DatabaseKey({KeyStore? store}) =>
      store == null ? _device : DatabaseKey._(store);

  DatabaseKey._(this._store);

  static final _device = DatabaseKey._(_DeviceKeyStore());
  final KeyStore _store;
  Future<String>? _pending;

  // Share concurrent requests without retaining the key after the read.
  Future<String> read({bool allowCreation = true}) =>
      _pending ??= _load(allowCreation).whenComplete(() => _pending = null);

  Future<String> _load(bool allowCreation) async {
    final saved = await _store.read();
    if (saved != null) {
      if (!RegExp(r'^[A-Za-z0-9_-]{43}=$').hasMatch(saved)) {
        throw StateError('The saved database key is invalid.');
      }
      return saved;
    }
    if (!allowCreation) {
      throw StateError('The existing database key is unavailable.');
    }

    final random = Random.secure();
    final key = base64Url.encode(List.generate(32, (_) => random.nextInt(256)));
    await _store.write(key);
    if (await _store.read() != key) {
      throw StateError('Could not verify the saved database key.');
    }
    return key;
  }
}
