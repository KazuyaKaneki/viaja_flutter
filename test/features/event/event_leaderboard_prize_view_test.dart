import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/presentation/views/event_speed_leaderboard_view.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_leaderboard_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_ketentuan_dialog.dart';

void main() {
  group('EventLeaderboardView and EventPrizeView UI Tests', () {
    testWidgets(
      'renders EventLeaderboardView with podium, sections, and sticky rank bar for Kamu',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventLeaderboardView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Klasemen'), findsOneWidget);
        expect(find.text('JEJAK NUSANTARA · BABAK 01'), findsOneWidget);
        expect(find.text('Nadira Putri'), findsOneWidget);
        expect(find.text('Dimas Arga'), findsOneWidget);
        expect(find.text('Maya Anindya'), findsOneWidget);
        expect(find.text('PENJELAJAH LAINNYA'), findsOneWidget);
        expect(find.text('Kunci & progres'), findsOneWidget);
        expect(find.text('Kamu'), findsWidgets);
        expect(find.text('0 dari 3 Lokasi'), findsOneWidget);
        expect(find.text('18'), findsWidgets);
      },
    );

    testWidgets(
      'displays updated sticky rank bar for Kamu after claiming keys',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        container
            .read(eventViewModelProvider.notifier)
            .validateCode('kawah_ijen', 'IJEN01');

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventLeaderboardView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kamu'), findsWidgets);
        expect(find.text('1 dari 3 Lokasi'), findsOneWidget);
        expect(find.text('2'), findsWidgets);
      },
    );

    testWidgets(
      'renders EventPrizeView elements: Grand Prize, Puncak Klasemen, Klaim XP, and Menu Event',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventPrizeView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hadiah & Menu Event'), findsOneWidget);
        expect(find.text('Jersey Real Madrid'), findsOneWidget);
        expect(find.text('GRAND PRIZE'), findsOneWidget);
        expect(find.text('PUNCAK KLASEMEN'), findsOneWidget);
        expect(find.text('BABAK BERJALAN'), findsOneWidget);
        expect(find.text('Nadira Putri'), findsOneWidget);
        expect(find.text('Peluang Tertinggi'), findsOneWidget);
        expect(find.text('Klasemen'), findsOneWidget);
        expect(find.text('MENU EVENT'), findsOneWidget);
        expect(find.text('Ketentuan Event'), findsOneWidget);
        expect(find.text('Tempat & Lokasi Event'), findsOneWidget);
        expect(find.text('Periode Event'), findsOneWidget);
        expect(find.text('10 - 24 Okt 2026'), findsOneWidget);
        expect(find.text('Tersedia setelah event berakhir'), findsOneWidget);
      },
    );

    testWidgets(
      'renders Klaim XP button states: active when completed, disabled when nonParticipant, and already claimed',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        final repo = container.read(eventRepositoryProvider);

        repo.setEventStatusForTesting(EventStatus.completed);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventPrizeView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mulai Berburu Kunci'), findsOneWidget);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.selesaiPemegangKunci);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventPrizeView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Klaim XP'), findsOneWidget);

        await tester.tap(find.text('Klaim XP'));
        await tester.pumpAndSettle();

        expect(find.text('Bonus XP Berhasil Diklaim!'), findsOneWidget);
        expect(
          find.text('Selamat! Kamu mendapatkan bonus +300 XP.'),
          findsOneWidget,
        );
        expect(find.text('Tutup'), findsOneWidget);

        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();

        expect(find.text('XP Sudah Diklaim'), findsOneWidget);
      },
    );

    testWidgets(
      'renders Puncak Klasemen card with Tidak Ada Pemenang when event completed with no 3-key winner',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);
        final repo = container.read(eventRepositoryProvider);

        repo.setEventStatusForTesting(EventStatus.completed);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventPrizeView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PUNCAK KLASEMEN'), findsOneWidget);
        expect(find.text('BABAK SELESAI'), findsOneWidget);
        expect(find.text('Tidak Ada Pemenang'), findsOneWidget);
        expect(find.text('Nadira Putri'), findsOneWidget);
        expect(find.text('1 Kunci'), findsOneWidget);
      },
    );

    testWidgets(
      'displays XP feedback corresponding to role (+100 XP for participant) after claiming',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = ProviderContainer();
        addTearDown(container.dispose);

        container
            .read(eventViewModelProvider.notifier)
            .applyScenario(EventDemoScenario.selesaiPeserta);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: EventPrizeView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Klaim XP'), findsOneWidget);
        await tester.tap(find.text('Klaim XP'));
        await tester.pumpAndSettle();

        expect(find.text('Bonus XP Berhasil Diklaim!'), findsOneWidget);
        expect(
          find.text('Selamat! Kamu mendapatkan bonus +100 XP.'),
          findsOneWidget,
        );
        expect(find.text('Tutup'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates from EventView prize button to EventPrizeView and back',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.emoji_events_outlined));
        await tester.pumpAndSettle();

        expect(find.byType(EventPrizeView), findsOneWidget);
        expect(find.text('Hadiah & Menu Event'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(EventView), findsOneWidget);
        expect(find.byType(EventPrizeView), findsNothing);
      },
    );

    testWidgets(
      'navigates from EventPrizeView to EventLeaderboardView via Klasemen button',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventPrizeView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Klasemen'));
        await tester.pumpAndSettle();

        expect(find.byType(EventSpeedLeaderboardView), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(EventPrizeView), findsOneWidget);
        expect(find.byType(EventSpeedLeaderboardView), findsNothing);
      },
    );

    testWidgets(
      'navigates from EventPrizeView to EventKetentuanDialog and closes dialog',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventPrizeView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Ketentuan Event'));
        await tester.pumpAndSettle();

        expect(find.byType(EventKetentuanDialog), findsOneWidget);
        expect(find.text('Ketentuan & Mekanisme Event'), findsOneWidget);
        expect(find.text('Sistem 1 Kunci per Destinasi'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(EventKetentuanDialog), findsNothing);
        expect(find.byType(EventPrizeView), findsOneWidget);
      },
    );

    testWidgets(
      'navigates from EventPrizeView back to EventView via Tempat & Lokasi Event menu',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.emoji_events_outlined));
        await tester.pumpAndSettle();

        expect(find.byType(EventPrizeView), findsOneWidget);

        await tester.tap(find.text('Tempat & Lokasi Event'));
        await tester.pumpAndSettle();

        expect(find.byType(EventView), findsOneWidget);
        expect(find.byType(EventPrizeView), findsNothing);
      },
    );

    testWidgets(
      'navigates from EventView list rank bar to EventLeaderboardView',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventView())),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Klasemen'), findsOneWidget);

        await tester.tap(find.text('Klasemen'));
        await tester.pumpAndSettle();

        expect(find.byType(EventLeaderboardView), findsOneWidget);

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(EventView), findsOneWidget);
        expect(find.byType(EventLeaderboardView), findsNothing);
      },
    );

    testWidgets(
      'renders EventLeaderboardView on narrow 360dp width screen without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventLeaderboardView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Klasemen'), findsOneWidget);
      },
    );

    testWidgets(
      'renders EventPrizeView on narrow 360dp width screen without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EventPrizeView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hadiah & Menu Event'), findsOneWidget);
      },
    );

    testWidgets(
      'renders EventKetentuanDialog on narrow 360dp width screen without overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: EventKetentuanDialog(
                  terms: [
                    EventKetentuanItem(
                      number: 1,
                      title: 'Sistem 1 Kunci per Destinasi',
                      description: 'Setiap pos destinasi menyediakan 1 kunci.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Ketentuan & Mekanisme Event'), findsOneWidget);
      },
    );
  });
}
