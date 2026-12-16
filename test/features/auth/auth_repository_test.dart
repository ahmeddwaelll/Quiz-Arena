import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/auth/models/auth_exception.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A fresh in-memory database with the app's real tables.
Future<AppDatabase> _openTestDatabase() async {
  sqfliteFfiInit();
  final db = AppDatabase(
    opener: () => databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: AppDatabase.onConfigure,
        onCreate: AppDatabase.onCreate,
        singleInstance: false,
      ),
    ),
  );
  await db.database;
  return db;
}

/// A user that writes its uid into [deletedUids] when it is deleted.
// MockUser itself has non-final fields, so any subclass gets this warning.
// ignore: must_be_immutable
class _SpyUser extends MockUser {
  _SpyUser(this.deletedUids) : super(uid: 'new-user', email: 'x@test.com');
  final List<String> deletedUids;

  @override
  Future<void> delete() async => deletedUids.add(uid);
}

/// Creating an account signs in as the given [_SpyUser]
/// (the plain mock would make a brand-new user instead).
class _SpyAuth extends MockFirebaseAuth {
  _SpyAuth(_SpyUser user) : super(mockUser: user);

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) => signInWithCredential(null);
}

/// Sign-in always fails with the given Firebase code.
class _FailingAuth extends MockFirebaseAuth {
  _FailingAuth(this.code);
  final String code;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) => throw FirebaseAuthException(code: code);
}

void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;

  setUp(() async {
    db = await _openTestDatabase();
    firestore = FakeFirebaseFirestore();
  });
  tearDown(() => db.close());

  Future<List<Map<String, Object?>>> playerRows() async =>
      (await db.database).query('players');

  Future<void> savePlayerRow(Player player) async =>
      (await db.database).insert('players', player.toMap());

  test('AUTH-01 register with a free nickname', () async {
    final repo = AuthRepository(MockFirebaseAuth(), firestore, db);

    final player = await repo.register(
      email: 'sara@test.com',
      password: 'secret1',
      nickname: ' Sara ',
    );

    expect(player.nickname, 'Sara');
    expect(repo.currentPlayer, player);
    final profile = await firestore.doc('players/${player.id}').get();
    expect(profile.data()!['nickname'], 'Sara');
    expect(profile.data()!['nicknameLower'], 'sara');
    final nickname = await firestore.doc('nicknames/sara').get();
    expect(nickname.data()!['uid'], player.id);
    final rows = await playerRows();
    expect(rows.single['id'], player.id);
    expect(rows.single['nickname'], 'Sara');
  });

  test('AUTH-02 register with a taken nickname (other case)', () async {
    await firestore.doc('nicknames/sara').set({'uid': 'someone-else'});
    final deletedUids = <String>[];
    final repo = AuthRepository(_SpyAuth(_SpyUser(deletedUids)), firestore, db);

    await expectLater(
      repo.register(email: 'x@test.com', password: 'secret1', nickname: 'SARA'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.type,
          'type',
          AuthErrorType.nicknameTaken,
        ),
      ),
    );

    expect(deletedUids, ['new-user']);
    expect((await firestore.collection('players').get()).docs, isEmpty);
    expect(await playerRows(), isEmpty);
    expect(repo.currentPlayer, isNull);
  });

  test('AUTH-03 sign in loads the nickname from players/{uid}', () async {
    await firestore.doc('players/u1').set({
      'nickname': 'Sara',
      'email': 'sara@test.com',
    });
    final auth = MockFirebaseAuth(
      mockUser: MockUser(uid: 'u1', email: 'sara@test.com'),
    );
    final repo = AuthRepository(auth, firestore, db);

    await repo.signIn(email: 'sara@test.com', password: 'secret1');

    expect(repo.currentPlayer!.nickname, 'Sara');
    expect((await playerRows()).single['nickname'], 'Sara');
  });

  test('AUTH-04 wrong password gives a friendly message', () async {
    final repo = AuthRepository(_FailingAuth('wrong-password'), firestore, db);

    await expectLater(
      repo.signIn(email: 'sara@test.com', password: 'bad'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'Wrong email or password.',
        ),
      ),
    );
  });

  test('AUTH-05 network error on sign in', () async {
    final repo = AuthRepository(
      _FailingAuth('network-request-failed'),
      firestore,
      db,
    );

    await expectLater(
      repo.signIn(email: 'sara@test.com', password: 'secret1'),
      throwsA(
        isA<AuthException>().having(
          (e) => e.message,
          'message',
          'No internet connection.',
        ),
      ),
    );
  });

  test('AUTH-06 continue as guest', () async {
    final repo = AuthRepository(MockFirebaseAuth(), firestore, db);

    final player = await repo.signInAsGuest();

    expect(player.isGuest, isTrue);
    expect(player.nickname, 'Guest');
    final row = (await playerRows()).single;
    expect(row['id'], player.id);
    expect(row['is_guest'], 1);
  });

  group('AUTH-07 restoreSession', () {
    test('signed out gives null', () async {
      final repo = AuthRepository(MockFirebaseAuth(), firestore, db);
      expect(await repo.restoreSession(), isNull);
    });

    test('signed in uses the phone row (works offline)', () async {
      await savePlayerRow(
        Player(
          id: 'u1',
          nickname: 'Saved',
          isGuest: false,
          createdAt: DateTime(2026),
        ),
      );
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'u1'),
      );
      // Firestore is empty: the name can only come from SQLite.
      final repo = AuthRepository(auth, firestore, db);

      final player = await repo.restoreSession();

      expect(player!.nickname, 'Saved');
      expect(repo.currentPlayer, player);
    });

    test('signed in with no phone row reads Firestore and saves it', () async {
      await firestore.doc('players/u1').set({'nickname': 'Sara'});
      final auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'u1'),
      );
      final repo = AuthRepository(auth, firestore, db);

      final player = await repo.restoreSession();

      expect(player!.nickname, 'Sara');
      expect((await playerRows()).single['nickname'], 'Sara');
    });
  });

  test('AUTH-08 signOut clears the current player', () async {
    final repo = AuthRepository(MockFirebaseAuth(), firestore, db);
    await repo.signInAsGuest();

    await repo.signOut();

    expect(repo.currentPlayer, isNull);
    expect(await repo.restoreSession(), isNull);
  });
}
