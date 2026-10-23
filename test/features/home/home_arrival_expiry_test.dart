import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer();
    final sub = container.listen(homeArrivalViewModelProvider, (_, _) {});
    addTearDown(() {
      sub.close();
      container.dispose();
    });
  });

  CatalogDestination lawangSewu() =>
      DestinationCatalog.byId(DestinationCatalog.lawangSewu.id)!;

  test('an arrival stays while the user is near the destination', () {
    final destination = lawangSewu();
    container.read(homeArrivalViewModelProvider.notifier).arriveAt(destination);

    // About 100 m away.
    container
        .read(userLocationProvider.notifier)
        .simulateAt(destination.latitude + 0.0009, destination.longitude);

    final arrival = container.read(homeArrivalViewModelProvider);
    expect(arrival.isAtDestination, isTrue);
    expect(arrival.destinationId, destination.id);
  });

  test('an arrival ends when the user moves away', () {
    final destination = lawangSewu();
    container.read(homeArrivalViewModelProvider.notifier).arriveAt(destination);

    // About 1 km away.
    container
        .read(userLocationProvider.notifier)
        .simulateAt(destination.latitude + 0.009, destination.longitude);

    expect(
      container.read(homeArrivalViewModelProvider).isAtDestination,
      isFalse,
    );
  });

  test('the WIB day uses UTC+7', () {
    expect(
      HomeArrivalViewModel.wibDay(DateTime.utc(2026, 10, 22, 16, 59)),
      '2026-10-22',
    );
    expect(
      HomeArrivalViewModel.wibDay(DateTime.utc(2026, 10, 22, 17, 0)),
      '2026-10-23',
    );
  });
}
