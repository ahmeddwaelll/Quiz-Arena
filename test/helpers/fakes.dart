import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:quiz_arena/core/database/app_database.dart';
import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';

import 'fake_firebase.dart';
import 'sample_data.dart';

// Shared fakes. Add yours here.

/// The real AuthRepository on fake Firebase, already signed in as [player]
/// (default [samplePlayer]), or signed out with `signedIn: false`.
///
/// ```dart
/// final auth = FakeAuthRepository(db: await openTestDatabase());
/// ```
class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({
    required AppDatabase db,
    Player? player,
    bool signedIn = true,
  }) : super(
         fakeAuth(signedIn: signedIn, uid: (player ?? samplePlayer).id),
         FakeFirebaseFirestore(),
         db,
       ) {
    currentPlayer = signedIn ? (player ?? samplePlayer) : null;
  }
}

/// Network state for ConnectivityService: [current] is what a check returns,
/// add to [changes] to simulate Wi-Fi going on or off.
///
/// ```dart
/// final network = FakeConnectivity();
/// final connectivity = ConnectivityService(network);
/// network.changes.add([ConnectivityResult.wifi]); // back online
/// ```
class FakeConnectivity implements Connectivity {
  List<ConnectivityResult> current = [ConnectivityResult.none];
  final changes = StreamController<List<ConnectivityResult>>();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}
