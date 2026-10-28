import 'package:alnetto/features/profile/infrastructure/network_connectivity_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FakeNetworkConnectivityService', () {
    test('initializes with default connected state true', () async {
      final service = FakeNetworkConnectivityService();
      addTearDown(service.dispose);

      expect(await service.isConnected(), isTrue);
    });

    test('initializes with custom disconnected state', () async {
      final service = FakeNetworkConnectivityService(initialIsConnected: false);
      addTearDown(service.dispose);

      expect(await service.isConnected(), isFalse);
    });

    test('updates state and notifies stream listeners on setConnected', () async {
      final service = FakeNetworkConnectivityService();
      addTearDown(service.dispose);

      final emissions = <bool>[];
      final sub = service.watchIsConnected().listen(emissions.add);
      addTearDown(sub.cancel);

      expect(await service.isConnected(), isTrue);

      service.setConnected(isConnected: false);
      await pumpEventQueue();
      expect(emissions, equals([false]));
      expect(await service.isConnected(), isFalse);

      service.setConnected(isConnected: true);
      await pumpEventQueue();
      expect(emissions, equals([false, true]));
      expect(await service.isConnected(), isTrue);
    });
  });
}
