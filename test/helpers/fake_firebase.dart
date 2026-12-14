import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

export 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
export 'package:firebase_auth_mocks/firebase_auth_mocks.dart';

/// Firebase Auth without a network. Signed in as 'u1' by default.
///
/// ```dart
/// final firestore = FakeFirebaseFirestore(); // an empty, in-memory Firestore
/// final auth = fakeAuth();
/// final repo = AuthRepository(auth, firestore);
/// ```
MockFirebaseAuth fakeAuth({
  bool signedIn = true,
  String uid = 'u1',
  String email = 'a@b.c',
}) => MockFirebaseAuth(
  signedIn: signedIn,
  mockUser: MockUser(uid: uid, email: email),
);
