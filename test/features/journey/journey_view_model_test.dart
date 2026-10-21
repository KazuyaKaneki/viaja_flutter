import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/utils/journey_formatters.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  ProviderContainer buildContainer() {
    final container = ProviderContainer(
      overrides: [
        journeyClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 21, 9, 0),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('summarises total and weekly distance with a computed comparison', () {
    final state = buildContainer().read(journeyViewModelProvider);

    expect(state.totalKmLabel, '1.428 km');
    expect(state.weeklyGainLabel, '+12,5 km minggu ini');
    expect(state.monthlyTotalLabel, '48,6 km');
    expect(state.averageDailyLabel, '1,8 km');
    expect(state.comparison?.route, 'Jakarta–Surabaya');
    expect(state.comparisonLabel, '≈ 1,8× Jakarta–Surabaya');
  });

  test('derives stats from profile and check-in data', () {
    final container = buildContainer();
    final state = container.read(journeyViewModelProvider);

    expect(state.destinationsVisited, 42);
    expect(state.provincesExplored, 3);
    expect(state.checkIns, 57);
    expect(state.completedMissions, 24);

    container
        .read(checkedInDestinationsProvider.notifier)
        .checkIn(DestinationCatalog.candiPawonId);
    expect(container.read(journeyViewModelProvider).checkIns, 58);
  });

  test('builds the last 7 days ending today', () {
    final state = buildContainer().read(journeyViewModelProvider);

    expect(state.weekDays.length, 7);
    expect(state.weekDays.map((d) => d.label).toList(), [
      'Kam',
      'Jum',
      'Sab',
      'Min',
      'Sen',
      'Sel',
      'Rab',
    ]);
    expect(state.weekDays.last.isToday, isTrue);
    expect(state.weekDays.where((d) => d.isToday).length, 1);
    expect(state.weekDays.last.date, DateTime(2026, 10, 21));
    expect(state.maxDayKm, 3.2);
    expect(state.barRatio(state.weekDays[2]), 1);
    expect(state.barRatio(state.weekDays[1]), 0);
  });

  test('milestones track progress toward the next target', () {
    final state = buildContainer().read(journeyViewModelProvider);

    expect(
      state.milestones.map(state.milestoneStatus).toList(),
      [
        JourneyMilestoneStatus.reached,
        JourneyMilestoneStatus.reached,
        JourneyMilestoneStatus.current,
        JourneyMilestoneStatus.locked,
      ],
    );
    expect(state.targetKm, 2000);
    expect(state.milestoneProgressLabel, '1.428 / 2.000 km');
    expect(state.milestoneBannerLabel, '572 km lagi untuk Lencana Lintas Pulau');
    expect(state.milestoneTrackProgress, greaterThan(3 / 8));
    expect(state.milestoneTrackProgress, lessThan(5 / 8));
  });

  test('visited list maps catalog destinations and resolves navigation', () {
    final state = buildContainer().read(journeyViewModelProvider);

    expect(state.visits.length, 8);
    final borobudur = state.visits.first;
    expect(borobudur.name, 'Candi Borobudur');
    expect(borobudur.destinationId, DestinationCatalog.candiBorobudurId);
    expect(borobudur.target, JourneyVisitTarget.detail);
    expect(borobudur.dateLabel, '14 Okt 2026');
    expect(borobudur.distanceFromUserKm, lessThan(1));

    final bromo = state.visits.firstWhere((v) => v.name == 'Gunung Bromo');
    expect(bromo.destinationId, isNull);
    expect(bromo.target, JourneyVisitTarget.exploration);
    expect(bromo.distanceFromUserKm, greaterThan(200));

    final lawangSewu = state.visits.firstWhere((v) => v.name == 'Lawang Sewu');
    expect(lawangSewu.distanceLabel, '73 km dari lokasimu');
    final pantaiPink = state.visits.firstWhere((v) => v.name == 'Pantai Pink');
    expect(pantaiPink.distanceLabel, '1.035 km dari lokasimu');
    expect(borobudur.distanceLabel, '350 m dari lokasimu');
  });

  test('live exploration check-ins are prepended to the visited list', () {
    final container = buildContainer();
    container
        .read(checkedInDestinationsProvider.notifier)
        .checkIn(DestinationCatalog.candiPawonId);

    final state = container.read(journeyViewModelProvider);
    final first = state.visits.first;
    expect(state.visits.length, 9);
    expect(first.name, 'Candi Pawon');
    expect(first.dateLabel, startsWith('Hari ini · '));
    expect(first.target, JourneyVisitTarget.exploration);
    expect(first.destinationId, DestinationCatalog.candiPawonId);
  });

  test('share text mentions distance and destinations', () {
    final state = buildContainer().read(journeyViewModelProvider);
    expect(
      state.shareText,
      'Aku sudah menempuh 1.428 km dan menjelajahi 42 destinasi bersama Viaja! 🧭',
    );
  });

  test('formatters use Indonesian separators', () {
    expect(JourneyFormatters.decimal(12.5), '12,5');
    expect(JourneyFormatters.decimal(3), '3');
    expect(JourneyFormatters.decimal(1428.46), '1.428,5');
    expect(JourneyFormatters.wholeKm(1428.9), '1.428');
  });
}
