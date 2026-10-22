import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';

void main() {
  group('Tahap 5: Shared XP Provider and Synchronization Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('UserProgress domain model and constants calculate level progress and tier correctly', () {
      const initial = UserProgress();
      expect(initial.level, 14);
      expect(initial.currentXp, 1200);
      expect(initial.nextLevelXp, 4250);
      expect(initial.weeklyXp, 880);
      expect(initial.formattedCurrentXp, '1.200');
      expect(initial.formattedNextLevelXp, '4.250');
      expect(initial.formattedWeeklyXp, '880');
      expect(initial.formattedXpToNextTier, '320');
      expect(initial.formattedXpSummary, '1.200/4.250 XP');
      expect(initial.isTierTargetReached, isFalse);
      expect(initial.xpToNextTier, 320);
      expect(initial.levelProgressRatio, closeTo(1200 / 4250, 0.001));
      expect(initial.tierProgressRatio, closeTo(880 / 1200, 0.001));
    });

    test('UserProgressNotifier addXp increments currentXp and weeklyXp', () {
      final notifier = container.read(userProgressProvider.notifier);
      notifier.reset();
      notifier.addXp(400);

      final state = container.read(userProgressProvider);
      expect(state.level, 14);
      expect(state.currentXp, 1600);
      expect(state.nextLevelXp, 4250);
      expect(state.weeklyXp, 1280);
      expect(state.isTierTargetReached, isTrue);
      expect(state.xpToNextTier, 0);
      expect(state.formattedWeeklyXp, '1.280');
    });

    test('UserProgressNotifier addXp carries over overflow XP and increments level correctly', () {
      final notifier = container.read(userProgressProvider.notifier);
      notifier.reset();
      notifier.addXp(3250);

      final state = container.read(userProgressProvider);
      expect(state.level, 15);
      expect(state.currentXp, 200);
      expect(state.nextLevelXp, 4500);
      expect(state.formattedCurrentXp, '200');
      expect(state.formattedNextLevelXp, '4.500');
      expect(state.formattedXpSummary, '200/4.500 XP');
    });

    test('EventViewModel key claim awards +400 XP to userProgressProvider only once per location', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final xpNotifier = container.read(userProgressProvider.notifier);
      xpNotifier.reset();

      expect(container.read(userProgressProvider).currentXp, 1200);

      final res1 = vm.simulateQrScan('kawah_ijen');
      expect(res1.status, EventValidationStatus.success);
      expect(container.read(userProgressProvider).currentXp, 1600);
      expect(container.read(userProgressProvider).weeklyXp, 1280);

      final res2 = vm.simulateQrScan('kawah_ijen');
      expect(res2.status, EventValidationStatus.alreadyClaimed);
      expect(container.read(userProgressProvider).currentXp, 1600);
    });

    test('EventViewModel claimEventXpBonus awards role bonus XP to userProgressProvider', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final xpNotifier = container.read(userProgressProvider.notifier);
      xpNotifier.reset();

      vm.applyScenario(EventDemoScenario.selesaiPemenang);
      expect(container.read(userProgressProvider).level, 14);
      expect(container.read(userProgressProvider).currentXp, 2400);

      final bonusRes = vm.claimEventXpBonus();
      expect(bonusRes.isSuccess, isTrue);
      expect(bonusRes.xpAwarded, 500);
      expect(container.read(userProgressProvider).level, 14);
      expect(container.read(userProgressProvider).currentXp, 2900);

      final duplicateRes = vm.claimEventXpBonus();
      expect(duplicateRes.isSuccess, isFalse);
      expect(container.read(userProgressProvider).currentXp, 2900);
    });

    testWidgets(
      'HomeHeaderWidget renders dynamic level badge, progress bar, and summary',
      (tester) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: HomeHeaderWidget())),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lvl 14'), findsOneWidget);
        expect(find.text('1.200/4.250 XP'), findsOneWidget);

        container.read(userProgressProvider.notifier).addXp(3250);
        await tester.pumpAndSettle();

        expect(find.text('Lvl 15'), findsOneWidget);
        expect(find.text('200/4.500 XP'), findsOneWidget);
      },
    );

    testWidgets(
      'HomeEventBannerWidget reflects dynamic key progress and completed state',
      (tester) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(body: HomeEventBannerWidget()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('EVENT AKTIF'), findsOneWidget);
        expect(find.text('0/3 kunci'), findsOneWidget);
        expect(find.text('0%'), findsOneWidget);
        expect(find.text('Lanjutkan Event'), findsOneWidget);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.duaKunci);
        await tester.pumpAndSettle();

        expect(find.text('2/3 kunci'), findsOneWidget);
        expect(find.text('67%'), findsOneWidget);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.selesaiPemenang);
        await tester.pumpAndSettle();

        expect(find.text('EVENT SELESAI'), findsOneWidget);
        expect(find.text('Berakhir'), findsOneWidget);
        expect(find.text('Lihat Hasil'), findsOneWidget);
      },
    );

    testWidgets(
      'HubMisiView renders dynamic merged league card and active event card with live data',
      (tester) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: HubMisiView(showBackButton: false)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Level 14 Wanderer · 1.200/4.250 XP'), findsOneWidget);
        expect(
          find.textContaining(
            'Zona naik ke Liga Emas · unggul 30 XP dari peringkat 8 · reset ',
          ),
          findsOneWidget,
        );
        expect(find.text('880 XP minggu ini'), findsOneWidget);
        expect(find.text('EVENT AKTIF'), findsOneWidget);
        expect(find.text('Lanjutkan Event'), findsOneWidget);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.selesaiPemenang);
        await tester.pumpAndSettle();

        expect(find.text('EVENT SELESAI'), findsOneWidget);
        expect(find.text('Lihat Hasil'), findsOneWidget);
        expect(
          find.textContaining(
            'Zona naik ke Liga Emas · unggul 1.230 XP dari peringkat 8 · reset ',
          ),
          findsOneWidget,
        );
        expect(find.text('2.080 XP minggu ini'), findsOneWidget);
      },
    );

    testWidgets(
      'HubMisiView and HomeEventBannerWidget render on 360dp narrow screen without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        container.read(userProgressProvider.notifier).addXp(1200);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [HomeHeaderWidget(), HomeEventBannerWidget()],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
