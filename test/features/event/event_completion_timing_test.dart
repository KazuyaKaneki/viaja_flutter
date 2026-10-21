import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_leaderboard_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';

void main() {
  group('Event Completion and Timing Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('rejects claim with eventEnded when event is completed for both correct and incorrect code', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final repo = container.read(eventRepositoryProvider);

      repo.setEventStatusForTesting(EventStatus.completed);

      final validRes = vm.validateCode('kawah_ijen', 'IJEN01');
      expect(validRes.status, EventValidationStatus.eventEnded);
      expect(validRes.message, contains('Event sudah berakhir'));

      final wrongRes = vm.validateCode('kawah_ijen', 'SALAH1');
      expect(wrongRes.status, EventValidationStatus.eventEnded);
      expect(wrongRes.message, contains('Event sudah berakhir'));

      final qrRes = repo.simulateQrScan('kawah_ijen');
      expect(qrRes.status, EventValidationStatus.eventEnded);
    });

    test('scanning attempt after event completion does not assign participant role and leaves state unmutated', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final repo = container.read(eventRepositoryProvider);

      expect(repo.getUserRole(), EventParticipantRole.nonParticipant);

      repo.setEventStatusForTesting(EventStatus.completed);
      expect(repo.getUserRole(), EventParticipantRole.nonParticipant);

      final res = vm.validateCode('kawah_ijen', 'IJEN01');
      expect(res.status, EventValidationStatus.eventEnded);

      expect(repo.getUserRole(), EventParticipantRole.nonParticipant);
      expect(
        container.read(eventViewModelProvider).currentUserEntry.keysCount,
        0,
      );
    });

    test('scenario selesaiPeserta preserves participant role and allows claiming +100 XP bonus', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final repo = container.read(eventRepositoryProvider);

      vm.applyScenario(EventDemoScenario.selesaiPeserta);

      expect(repo.getUserRole(), EventParticipantRole.participant);
      expect(
        container.read(eventViewModelProvider).currentUserEntry.keysCount,
        0,
      );

      final claimRes = vm.claimEventXpBonus();
      expect(claimRes.isSuccess, isTrue);
      expect(claimRes.xpAwarded, 100);
      expect(claimRes.role, EventParticipantRole.participant);
      expect(claimRes.message, contains('bonus +100 XP'));
    });

    testWidgets(
      'renders disabled SCAN CODE and SCAN buttons labeled Event Berakhir when event is completed',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.selesaiTanpaPemenang);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Event Berakhir'), findsWidgets);
        final carouselBtn = tester.widget<ElevatedButton>(
          find.ancestor(
            of: find.text('Event Berakhir').first,
            matching: find.byType(ElevatedButton),
          ),
        );
        expect(carouselBtn.onPressed, isNull);

        await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Event Berakhir'), findsWidgets);
        final listBtn = tester.widget<ElevatedButton>(
          find.ancestor(
            of: find.text('Event Berakhir').first,
            matching: find.byType(ElevatedButton),
          ),
        );
        expect(listBtn.onPressed, isNull);
      },
    );

    testWidgets(
      'displays completion duration for 3-key participants and last claim time for 1-2 keys on leaderboard',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.tigaKunci);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventLeaderboardView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('9j 12m'), findsWidgets);
        expect(find.text('10 Okt 06:15'), findsWidgets);
      },
    );
  });
}
