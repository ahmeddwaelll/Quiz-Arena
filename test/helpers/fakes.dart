import 'package:quiz_arena/features/auth/models/player.dart';
import 'package:quiz_arena/features/auth/repositories/auth_repository.dart';

import 'fake_firebase.dart';
import 'sample_data.dart';

// Shared fakes. Add yours here.

/// The real AuthRepository on fake Firebase, already signed in as [player]
/// (default [samplePlayer]), or signed out with `signedIn: false`.
class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({Player? player, bool signedIn = true})
    : super(
        fakeAuth(signedIn: signedIn, uid: (player ?? samplePlayer).id),
        FakeFirebaseFirestore(),
      ) {
    currentPlayer = signedIn ? (player ?? samplePlayer) : null;
  }
}
