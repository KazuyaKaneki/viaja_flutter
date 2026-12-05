import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_filters.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';

class _RepoToggleNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void flip() => state = !state;
}

final _repoToggleProvider = NotifierProvider<_RepoToggleNotifier, bool>(
  _RepoToggleNotifier.new,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('explorationRepositoryProvider update defers _refresh() via microtask and checks ref.mounted (C-004)', () async {
    final container = ProviderContainer(
      overrides: [
        explorationRepositoryProvider.overrideWith((ref) {
          final toggled = ref.watch(_repoToggleProvider);
          final overlay = toggled
              ? DestinationOverlay.build(const [
                  RemoteDestination(
                    id: 999,
                    name: 'Museum Baru',
                    slug: 'museum-baru',
                    categoryName: 'Wisata Budaya',
                    latitude: -7.6079,
                    longitude: 110.2038,
                    checkInRadiusMeters: 150,
                    description: 'Deskripsi',
                    address: 'Magelang, Jawa Tengah',
                    rating: 4.8,
                    reviewCount: 10,
                  ),
                ])
              : const DestinationOverlay.empty();
          return ExplorationRepositoryImpl(overlay: overlay);
        }),
      ],
    );

    // The default 50 km nearby filter is measured from the simulated user
    // location, so Java fixtures would be filtered out. This test only cares
    // about repository rebuild propagation, so lift the radius filter.
    container
        .read(explorationViewModelProvider.notifier)
        .applyFilters(const ExplorationFilters());
    final initialCount = container
        .read(explorationViewModelProvider)
        .destinations
        .length;

    // Trigger repository rebuild: state update is deferred to a microtask.
    container.read(_repoToggleProvider.notifier).flip();
    expect(
      container.read(explorationViewModelProvider).destinations.length,
      initialCount,
    );

    // After microtask drains, the new destination is reflected.
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(explorationViewModelProvider).destinations.length,
      greaterThan(initialCount),
    );

    // Disposing before the deferred microtask fires must not throw.
    container.read(_repoToggleProvider.notifier).flip();
    container.dispose();
    await Future<void>.delayed(Duration.zero);
  });

  testWidgets(
    'Consumer watching explorationViewModelProvider renders cleanly when repository updates',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          explorationRepositoryProvider.overrideWith((ref) {
            ref.watch(_repoToggleProvider);
            return ExplorationRepositoryImpl(
              overlay: const DestinationOverlay.empty(),
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                final state = ref.watch(explorationViewModelProvider);
                return Text('Count: ${state.destinations.length}');
              },
            ),
          ),
        ),
      );

      container.read(_repoToggleProvider.notifier).flip();
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
