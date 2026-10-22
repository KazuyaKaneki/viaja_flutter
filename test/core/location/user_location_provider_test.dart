import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_fix.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';

import '../../helpers/fake_location_service.dart';

ProviderContainer _container(FakeLocationService service) {
  final container = ProviderContainer(
    overrides: [locationServiceProvider.overrideWithValue(service)],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('UserLocationNotifier', () {
    test('granted access uses last known fix, then live GPS updates', () async {
      final lastKnown = FakeLocationService.gpsFix(
        latitude: -6.99,
        longitude: 110.42,
      ).copyWith(source: LocationSource.lastKnown);
      final service = FakeLocationService(lastKnown: lastKnown);
      final container = _container(service);

      container.read(userLocationProvider);
      await _settle();

      var state = container.read(userLocationProvider);
      expect(state.access, LocationAccess.granted);
      expect(state.effectiveFix.latitude, -6.99);
      expect(
        state.checkInIssue(DateTime.now()),
        CheckInLocationIssue.waitingForFix,
      );

      service.fixes.add(FakeLocationService.gpsFix());
      await _settle();

      state = container.read(userLocationProvider);
      expect(state.effectiveFix.isLive, isTrue);
      expect(state.checkInIssue(DateTime.now()), isNull);
      expect(service.watchCount, 1);
    });

    test('without a fix the simulated position is used', () async {
      final service = FakeLocationService(access: LocationAccess.unsupported);
      final container = _container(service);

      container.read(userLocationProvider);
      await _settle();

      final state = container.read(userLocationProvider);
      expect(state.isUsingFallback, isTrue);
      expect(
        state.effectiveFix.latitude,
        DestinationCatalog.simulatedUserLatitude,
      );
      expect(
        state.checkInIssue(DateTime.now()),
        CheckInLocationIssue.permissionDenied,
      );
    });

    test('requestAccess asks the OS when permission is denied', () async {
      final service = FakeLocationService(
        access: LocationAccess.denied,
        accessAfterRequest: LocationAccess.granted,
      );
      final container = _container(service);

      final result = await container
          .read(userLocationProvider.notifier)
          .requestAccess();

      expect(result, LocationAccess.granted);
      expect(service.requestCount, 1);
      expect(
        container.read(userLocationProvider).access,
        LocationAccess.granted,
      );
    });

    test('requestAccess opens Settings when denied forever', () async {
      final service = FakeLocationService(access: LocationAccess.deniedForever);
      final container = _container(service);

      await container.read(userLocationProvider.notifier).requestAccess();

      expect(service.requestCount, 0);
      expect(service.openedSettings, [LocationAccess.deniedForever]);
    });

    test('checkInIssue flags mocked, inaccurate, stale and approximate', () {
      final now = DateTime(2026, 10, 22, 10);
      UserLocationState withFix(LocationFix fix, {bool approximate = false}) {
        return UserLocationState(
          access: LocationAccess.granted,
          fix: fix,
          isApproximate: approximate,
        );
      }

      expect(
        withFix(FakeLocationService.gpsFix(isMocked: true, timestamp: now))
            .checkInIssue(now),
        CheckInLocationIssue.mocked,
      );
      expect(
        withFix(FakeLocationService.gpsFix(accuracy: 80, timestamp: now))
            .checkInIssue(now),
        CheckInLocationIssue.inaccurate,
      );
      expect(
        withFix(
          FakeLocationService.gpsFix(
            timestamp: now.subtract(const Duration(minutes: 5)),
          ),
        ).checkInIssue(now),
        CheckInLocationIssue.stale,
      );
      expect(
        withFix(
          FakeLocationService.gpsFix(timestamp: now),
          approximate: true,
        ).checkInIssue(now),
        CheckInLocationIssue.approximate,
      );
      expect(
        const UserLocationState(access: LocationAccess.serviceDisabled)
            .checkInIssue(now),
        CheckInLocationIssue.serviceDisabled,
      );
    });

    test('refreshFix stores a fresh GPS position', () async {
      final service = FakeLocationService(
        current: FakeLocationService.gpsFix(latitude: -7.7),
      );
      final container = _container(service);
      container.read(userLocationProvider);
      await _settle();

      final fix = await container
          .read(userLocationProvider.notifier)
          .refreshFix();

      expect(fix?.latitude, -7.7);
      expect(container.read(userLocationProvider).fix?.latitude, -7.7);
    });

    test('demo position overrides GPS and allows check-in', () async {
      final service = FakeLocationService(access: LocationAccess.denied);
      final container = _container(service);
      final notifier = container.read(userLocationProvider.notifier);

      notifier.simulateAt(-7.608220, 110.203850);
      var state = container.read(userLocationProvider);
      expect(state.isDemo, isTrue);
      expect(state.effectiveFix.latitude, -7.608220);
      expect(state.checkInIssue(DateTime.now()), isNull);
      expect(await notifier.refreshFix(), same(state.demoFix));

      notifier.clearSimulation();
      state = container.read(userLocationProvider);
      expect(state.isDemo, isFalse);
    });

    test('a failing position stream is not restarted in a loop', () async {
      final service = FakeLocationService();
      final container = _container(service);
      container.read(userLocationProvider);
      await _settle();

      service.fixes.addError(StateError('gps lost'));
      await _settle();
      await _settle();

      expect(service.watchCount, 1);
    });
  });

  group('HomeViewModel follows location access', () {
    test('denied access shows the missing permission state', () async {
      final service = FakeLocationService(access: LocationAccess.denied);
      final container = _container(service);

      container.read(homeViewModelProvider);
      await _settle();

      final home = container.read(homeViewModelProvider);
      expect(home.variation, HomeVariation.missingPermission);
      expect(home.isGpsEnabled, isFalse);
    });

    test(
      'enableGps requests permission and stays enabled when granted',
      () async {
        final service = FakeLocationService(
          access: LocationAccess.denied,
          accessAfterRequest: LocationAccess.granted,
        );
        final container = _container(service);
        container.read(homeViewModelProvider);
        await _settle();

        container.read(homeViewModelProvider.notifier).enableGps();
        expect(container.read(homeViewModelProvider).isGpsEnabled, isTrue);
        await _settle();

        expect(service.requestCount, 1);
        expect(container.read(homeViewModelProvider).isGpsEnabled, isTrue);
        expect(
          container.read(homeViewModelProvider).variation,
          HomeVariation.main,
        );
      },
    );

    test('enableGps falls back to the warning when the user refuses', () async {
      final service = FakeLocationService(access: LocationAccess.denied);
      final container = _container(service);
      container.read(homeViewModelProvider);
      await _settle();

      container.read(homeViewModelProvider.notifier).enableGps();
      await _settle();
      await _settle();

      expect(container.read(homeViewModelProvider).isGpsEnabled, isFalse);
    });

    test('Home built after a refusal starts in the warning state', () async {
      final service = FakeLocationService(access: LocationAccess.denied);
      final container = _container(service);

      container.read(userLocationProvider);
      await _settle();
      final home = container.read(homeViewModelProvider);

      expect(home.variation, HomeVariation.missingPermission);
      expect(home.isGpsEnabled, isFalse);
    });

    test('unsupported platforms keep the current GPS flag', () async {
      final service = FakeLocationService(access: LocationAccess.unsupported);
      final container = _container(service);

      container.read(homeViewModelProvider);
      await _settle();

      expect(container.read(homeViewModelProvider).isGpsEnabled, isTrue);
    });
  });
}
