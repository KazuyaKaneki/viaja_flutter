import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

void main() {
  group('EventDemoScenario Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('initializes with EventDemoScenario.awal with rank 18, 0 keys, and nonParticipant role', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final state = container.read(eventViewModelProvider);

      expect(vm.currentScenario, EventDemoScenario.awal);
      expect(state.currentUserEntry.rank, 18);
      expect(state.currentUserEntry.keysCount, 0);
      expect(state.activeBabak.status, EventStatus.active);
      expect(vm.getUserRole(), EventParticipantRole.nonParticipant);
      expect(
        state.locations.every((l) => l.status == EventKeyStatus.available),
        isTrue,
      );
    });

    test(
      'scenario satuKunci sets rank 2, 1 key, keyHolder role, and Ijen claimed',
      () {
        final vm = container.read(eventViewModelProvider.notifier);

        vm.applyScenario(EventDemoScenario.satuKunci);
        final state = container.read(eventViewModelProvider);

        expect(vm.currentScenario, EventDemoScenario.satuKunci);
        expect(state.currentUserEntry.rank, 2);
        expect(state.currentUserEntry.keysCount, 1);
        expect(vm.getUserRole(), EventParticipantRole.keyHolder);
        expect(state.locations[0].status, EventKeyStatus.claimed);
        expect(state.locations[1].status, EventKeyStatus.available);
        expect(state.locations[2].status, EventKeyStatus.available);
      },
    );

    test('scenario duaKunci sets rank 1, 2 keys, keyHolder role, and Ijen + Kumbolo claimed', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.duaKunci);
      final state = container.read(eventViewModelProvider);

      expect(vm.currentScenario, EventDemoScenario.duaKunci);
      expect(state.currentUserEntry.rank, 1);
      expect(state.currentUserEntry.keysCount, 2);
      expect(vm.getUserRole(), EventParticipantRole.keyHolder);
      expect(state.locations[0].status, EventKeyStatus.claimed);
      expect(state.locations[1].status, EventKeyStatus.claimed);
      expect(state.locations[2].status, EventKeyStatus.available);
    });

    test('scenario tigaKunci sets rank 1, 3 keys, winner role, and all 3 locations claimed', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.tigaKunci);
      final state = container.read(eventViewModelProvider);

      expect(vm.currentScenario, EventDemoScenario.tigaKunci);
      expect(state.currentUserEntry.rank, 1);
      expect(state.currentUserEntry.keysCount, 3);
      expect(vm.getUserRole(), EventParticipantRole.winner);
      expect(
        state.locations.every((l) => l.status == EventKeyStatus.claimed),
        isTrue,
      );
    });

    test('scenario selesaiPeserta sets event completed, 0 keys, participant role, and +100 XP claimable', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.selesaiPeserta);
      final state = container.read(eventViewModelProvider);

      expect(state.activeBabak.status, EventStatus.completed);
      expect(state.currentUserEntry.keysCount, 0);
      expect(vm.getUserRole(), EventParticipantRole.participant);

      final claimRes = vm.claimEventXpBonus();
      expect(claimRes.isSuccess, isTrue);
      expect(claimRes.xpAwarded, 100);
      expect(claimRes.message, contains('+100 XP'));
    });

    test('scenario selesaiPemegangKunci sets event completed, 1 key, keyHolder role, and +300 XP claimable', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.selesaiPemegangKunci);
      final state = container.read(eventViewModelProvider);

      expect(state.activeBabak.status, EventStatus.completed);
      expect(state.currentUserEntry.keysCount, 1);
      expect(vm.getUserRole(), EventParticipantRole.keyHolder);

      final claimRes = vm.claimEventXpBonus();
      expect(claimRes.isSuccess, isTrue);
      expect(claimRes.xpAwarded, 300);
      expect(claimRes.message, contains('+300 XP'));
    });

    test('scenario selesaiPemenang sets event completed, 3 keys, legitimate winner role with Kamu as winner, and +500 XP claimable', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.selesaiPemenang);
      final state = container.read(eventViewModelProvider);

      expect(state.activeBabak.status, EventStatus.completed);
      expect(state.activeBabak.officialWinnerName, 'Kamu');
      expect(state.currentUserEntry.rank, 1);
      expect(state.currentUserEntry.keysCount, 3);
      expect(vm.getUserRole(), EventParticipantRole.winner);

      final claimRes = vm.claimEventXpBonus();
      expect(claimRes.isSuccess, isTrue);
      expect(claimRes.xpAwarded, 500);
      expect(claimRes.message, contains('+500 XP'));
    });

    test('scenario selesaiTanpaPemenang sets event completed, no 3-key winner, and officialWinnerName is null', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.selesaiTanpaPemenang);
      final state = container.read(eventViewModelProvider);

      expect(state.activeBabak.status, EventStatus.completed);
      expect(state.activeBabak.officialWinnerName, isNull);
      expect(state.leaderboard.every((e) => e.keysCount < 3), isTrue);
      expect(vm.getUserRole(), EventParticipantRole.nonParticipant);
    });

    test('scenario selesaiXpSudahDiklaim sets event completed, bonusClaimed true, and claim bonus fails as already claimed', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.selesaiXpSudahDiklaim);
      final state = container.read(eventViewModelProvider);

      expect(state.activeBabak.status, EventStatus.completed);
      expect(state.activeBabak.bonusClaimed, isTrue);

      final claimRes = vm.claimEventXpBonus();
      expect(claimRes.isSuccess, isFalse);
      expect(claimRes.message, contains('sudah pernah diklaim'));
    });

    test('resetEvent restores state back to scenario awal', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.applyScenario(EventDemoScenario.selesaiPemenang);
      expect(vm.currentScenario, EventDemoScenario.selesaiPemenang);

      vm.resetEvent();
      final state = container.read(eventViewModelProvider);

      expect(vm.currentScenario, EventDemoScenario.awal);
      expect(state.currentUserEntry.rank, 18);
      expect(state.currentUserEntry.keysCount, 0);
      expect(state.activeBabak.status, EventStatus.active);
      expect(
        state.locations.every((l) => l.status == EventKeyStatus.available),
        isTrue,
      );
    });

    testWidgets(
      'switching scenario updates reactive UI in EventView and EventPrizeView',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventView()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await tester.pumpAndSettle();

        expect(find.textContaining('0 Kunci'), findsOneWidget);
        expect(find.text('#18'), findsOneWidget);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.duaKunci);
        await tester.pumpAndSettle();

        expect(find.textContaining('2 Kunci'), findsOneWidget);
        expect(find.text('#1'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.emoji_events_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Hadiah & Menu Event'), findsOneWidget);
        expect(find.text('Tersedia setelah event berakhir'), findsOneWidget);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.selesaiPemenang);
        await tester.pumpAndSettle();

        expect(find.text('Klaim XP'), findsOneWidget);
        expect(find.text('BABAK SELESAI'), findsOneWidget);
        expect(find.text('Pemenang Grand Prize'), findsOneWidget);
      },
    );

    testWidgets(
      'renders demo switcher pill in MainNavigationScaffold and triggers scenario selection',
      (tester) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: MainNavigationScaffold()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.layers_rounded), findsOneWidget);
        await tester.tap(find.byIcon(Icons.layers_rounded));
        await tester.pumpAndSettle();

        expect(find.text('SIMULASI LOKASI'), findsOneWidget);
        expect(find.text('DEMO EVENT'), findsOneWidget);
        expect(find.text('4. Tiga Kunci (Lengkap)'), findsOneWidget);
        expect(find.text('↺ Reset Event ke Awal'), findsOneWidget);

        await tester.tap(find.text('4. Tiga Kunci (Lengkap)'));
        await tester.pumpAndSettle();

        expect(
          container.read(eventViewModelProvider).currentUserEntry.keysCount,
          3,
        );
        expect(container.read(eventViewModelProvider).currentUserEntry.rank, 1);
      },
    );
  });
}
