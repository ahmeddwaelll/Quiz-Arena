import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/sync/connectivity_service.dart';

import '../../helpers/fakes.dart';

void main() {
  test(
    'CON-01 [none] is offline, [wifi] and [mobile, none] are online',
    () async {
      final fake = FakeConnectivity();
      final service = ConnectivityService(fake);

      fake.current = [ConnectivityResult.none];
      expect(await service.isOnline(), isFalse);

      fake.current = [ConnectivityResult.wifi];
      expect(await service.isOnline(), isTrue);

      fake.current = [ConnectivityResult.mobile, ConnectivityResult.none];
      expect(await service.isOnline(), isTrue);
    },
  );

  test('CON-01 onlineChanges emits only when online/offline changes', () async {
    final fake = FakeConnectivity();
    final events = ConnectivityService(fake).onlineChanges.toList();

    fake.changes
      ..add([ConnectivityResult.wifi])
      ..add([ConnectivityResult.mobile]) // still online: no event
      ..add([ConnectivityResult.none])
      ..add([ConnectivityResult.wifi]);
    await fake.changes.close();

    expect(await events, [true, false, true]);
  });
}
