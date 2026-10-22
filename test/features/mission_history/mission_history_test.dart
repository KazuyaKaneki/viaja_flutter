import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_focus_provider.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_pin_zoom.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/mission_history/presentation/view_models/mission_history_view_model.dart';
import 'package:viaja_app/features/mission_history/presentation/views/mission_history_view.dart';

void useView(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _borobudurMission = ExplorationMission(
  id: 'mgl-borobudur-challenge',
  title: 'Tantangan Borobudur',
  xpReward: 1200,
  waypointCount: 5,
  durationMinutes: 80,
  difficulty: 'Tingkat Sedang',
);

void main() {
  group('pin zoom scale', () {
    test('keeps full size when zoomed in and shrinks when zoomed out', () {
      expect(ExplorationPinZoom.scaleFor(15), 1);
      expect(ExplorationPinZoom.scaleFor(13), 1);
      expect(ExplorationPinZoom.scaleFor(5), ExplorationPinZoom.minimumScale);
      final mid = ExplorationPinZoom.scaleFor(10);
      expect(mid, greaterThan(ExplorationPinZoom.minimumScale));
      expect(mid, lessThan(1));
      expect(
        ExplorationPinZoom.scaleFor(9),
        lessThan(ExplorationPinZoom.scaleFor(11)),
      );
    });
  });

  group('mission badge catalog', () {
    test('maps known missions and derives a fallback badge', () {
      final known = MissionBadgeCatalog.forMission(
        missionId: 'mgl-borobudur-challenge',
        title: 'Tantangan Borobudur',
        xpReward: 1200,
      );
      expect(known.fullName, 'Borobudur · Master Kuil');
      expect(known.rarity, MissionBadgeRarity.epic);

      final fallback = MissionBadgeCatalog.forMission(
        missionId: 'unknown',
        title: 'Misi Baru',
        xpReward: 2000,
      );
      expect(fallback.name, 'Misi Baru');
      expect(fallback.rarity, MissionBadgeRarity.legendary);
    });
  });

  group('exploration mission card badge', () {
    Future<void> pumpCard(WidgetTester tester, {required bool completed}) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ExplorationMissionCard(
                mission: _borobudurMission,
                isAtLocation: false,
                isCompleted: completed,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('available mission previews the badge to earn', (tester) async {
      useView(tester, const Size(390, 844));
      await pumpCard(tester, completed: false);
      expect(find.byKey(const ValueKey('mission-card-badge')), findsOneWidget);
      expect(find.text('LENCANA YANG DIPEROLEH'), findsOneWidget);
      expect(find.text('Borobudur · Master Kuil'), findsOneWidget);
      expect(find.text('Epic'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('completed mission shows the earned badge', (tester) async {
      useView(tester, const Size(520, 700));
      await pumpCard(tester, completed: true);
      expect(find.text('LENCANA DIRAIH'), findsOneWidget);
      expect(find.text('Borobudur · Master Kuil'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('mission history state', () {
    test('sorts newest first and filters by category', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final state = container.read(missionHistoryViewModelProvider);
      expect(state.latest?.title, 'Jejak Kota Lama');
      expect(state.missions.length, 6);
      expect(state.totalXp, 1510);
      expect(state.months.first.missions.length, 2);

      container
          .read(missionHistoryViewModelProvider.notifier)
          .setFilter(MissionHistoryFilter.alam);
      final alam = container.read(missionHistoryViewModelProvider);
      expect(alam.visibleMissions.length, 3);
      expect(alam.countFor(MissionHistoryFilter.bahari), 0);
    });
  });

  group('mission history UI', () {
    testWidgets('hub misi shows the Riwayat Misi title and opens history', (
      tester,
    ) async {
      useView(tester, const Size(390, 4200));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HubMisiView())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Misi'), findsOneWidget);
      expect(find.text('Jejak Kota Lama'), findsOneWidget);
      expect(find.text('Selesai 28 Sep 2026 · +400 XP'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('hub-misi-history-card')));
      await tester.pumpAndSettle();
      expect(find.byType(MissionHistoryView), findsOneWidget);
      expect(find.text('6 cap misi terkumpul'), findsOneWidget);
    });

    testWidgets('timeline groups by month and filter shows empty state', (
      tester,
    ) async {
      useView(tester, const Size(390, 3000));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: MissionHistoryView())),
      );
      await tester.pumpAndSettle();
      expect(find.text('September 2026'), findsOneWidget);
      expect(find.text('Juli 2026'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('mission-history-entry-ijen-blue-fire')),
        findsOneWidget,
      );

      final bahari = find.byKey(
        const ValueKey('mission-history-filter-bahari'),
      );
      await tester.ensureVisible(bahari);
      await tester.pumpAndSettle();
      await tester.tap(bahari);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('mission-history-empty')),
        findsOneWidget,
      );
      expect(find.text('Belum ada cap Bahari'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('detail sheet lists waypoints and focuses map', (tester) async {
      useView(tester, const Size(390, 844));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: MissionHistoryView()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('mission-history-entry-kota-lama-jejak')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('mission-history-detail')),
        findsOneWidget,
      );
      expect(find.text('Jejak Waypoint'), findsOneWidget);
      expect(find.text('Stasiun Tawang'), findsOneWidget);
      expect(find.text('Kota Lama · Penjelajah Kolonial'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('mission-history-show-map')));
      await tester.pumpAndSettle();
      expect(
        container.read(explorationFocusDestinationProvider),
        'kota-lama-semarang',
      );
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    });

    testWidgets('history fits a narrow phone without overflow', (tester) async {
      useView(tester, const Size(320, 640));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: MissionHistoryView())),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.byKey(const ValueKey('mission-stamp-ijen-blue-fire')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Titik Api Biru'), findsOneWidget);
    });
  });
}
