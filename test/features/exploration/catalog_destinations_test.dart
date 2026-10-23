import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/location/location_service.dart';
import 'package:viaja_app/features/exploration/data/repositories/exploration_repository_impl.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

import '../../helpers/fake_location_service.dart';

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('Catalog destinations in Exploration', () {
    test('every catalog destination is in the exploration data', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final repository = container.read(explorationRepositoryProvider);

      for (final catalog in DestinationCatalog.all) {
        expect(
          repository.getDestinationById(catalog.id),
          isNotNull,
          reason: catalog.name,
        );
      }
      final kotaLama = repository.getDestinationById(
        DestinationCatalog.kotaLamaSemarangId,
      )!;
      expect(kotaLama.mission, isNull);
      expect(kotaLama.assetPath, DestinationCatalog.kotaLamaSemarang.imagePath);
    });

    test('built-in destinations are not duplicated', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final ids = container
          .read(explorationRepositoryProvider)
          .getAllDestinations()
          .map((d) => d.id)
          .toList();
      expect(ids.toSet().length, ids.length);
      expect(
        ExplorationRepositoryImpl.builtInIds,
        contains(DestinationCatalog.candiBorobudurId),
      );
    });

    test('a user in Semarang sees Semarang destinations nearby', () async {
      final service = FakeLocationService();
      final container = ProviderContainer(
        overrides: [locationServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);
      container.read(explorationViewModelProvider);
      await _settle();

      // Near Tugu Muda, about 200 m from Lawang Sewu.
      service.fixes.add(
        FakeLocationService.gpsFix(latitude: -6.9825, longitude: 110.4092),
      );
      await _settle();

      final nearby = container
          .read(explorationViewModelProvider)
          .destinations
          .map((d) => d.id);
      expect(nearby, contains(DestinationCatalog.lawangSewuId));
      expect(nearby, contains(DestinationCatalog.kotaLamaSemarangId));
      expect(nearby, isNot(contains(DestinationCatalog.candiBorobudurId)));
    });
  });

  group('Streak today', () {
    StreakState stateWith({required bool activeToday}) {
      final now = DateTime(2026, 10, 22, 15);
      final base = MockStreakRepository().getStreak(today: now);
      return StreakState(
        data: StreakData(
          currentStreak: 1,
          recordStreak: 1,
          activeSince: DateTime(2026, 10, 22),
          lastActiveDate: DateTime(2026, 10, 22),
          activeDays: {if (activeToday) DateTime(2026, 10, 22)},
          milestones: base.milestones,
          shieldsUsed: 0,
          dailyXpReward: 200,
        ),
        now: now,
        visibleMonth: DateTime(2026, 10),
      );
    }

    test('an active today counts as done', () {
      final state = stateWith(activeToday: true);
      expect(state.isActiveToday, isTrue);
      expect(state.dayStatus(DateTime(2026, 10, 22)), StreakWeekDayStatus.done);
      expect(state.weekDoneCount, 1);
    });

    test('an inactive today is still waiting', () {
      final state = stateWith(activeToday: false);
      expect(state.isActiveToday, isFalse);
      expect(
        state.dayStatus(DateTime(2026, 10, 22)),
        StreakWeekDayStatus.today,
      );
      expect(state.weekDoneCount, 0);
    });
  });
}
