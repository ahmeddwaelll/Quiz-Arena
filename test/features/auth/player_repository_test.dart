import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/features/auth/repositories/player_repository.dart';

void main() {
  test('PLY-01 findByNickname trims and ignores case', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.doc('nicknames/sara').set({'uid': 'u1'});
    await firestore.doc('players/u1').set({
      'nickname': 'Sara',
      'email': 'sara@test.com',
    });
    final repo = PlayerRepository(firestore);

    final sara = await repo.findByNickname('  Sara ');
    expect(sara!.id, 'u1');
    expect(sara.nickname, 'Sara');

    expect(await repo.findByNickname('nobody'), isNull);
  });
}
