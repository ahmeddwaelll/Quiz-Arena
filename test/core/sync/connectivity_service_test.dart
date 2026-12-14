import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/sync/connectivity_service.dart';

/// Returns [current] on check and lets the test push changes.
class FakeConnectivity implements Connectivity {
  List<ConnectivityResult> current = [ConnectivityResult.none];
  final changes = StreamController<List<ConnectivityResult>>();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}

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
