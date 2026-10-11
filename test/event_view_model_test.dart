import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_manual_code_dialog.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';

void main() {
  group('EventViewModel Foundation Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('initializes with Babak 01, 3 locations, and user at rank 18 with 0 keys and null claimedAt', () {
      final state = container.read(eventViewModelProvider);

      expect(state.activeBabak.roundTitle, 'JEJAK NUSANTARA · BABAK 01');
      expect(state.activeBabak.title, 'Berburu Cahaya Timur');
      expect(state.activeBabak.totalParticipants, 128);
      expect(state.locations.length, 3);

      final ijen = state.locations[0];
      final kumbolo = state.locations[1];
      final borobudur = state.locations[2];

      expect(ijen.id, 'kawah_ijen');
      expect(ijen.status, EventKeyStatus.available);
      expect(ijen.clues.length, 3);

      expect(kumbolo.id, 'ranu_kumbolo');
      expect(kumbolo.status, EventKeyStatus.available);

      expect(borobudur.id, 'candi_borobudur');
      expect(borobudur.status, EventKeyStatus.available);

      expect(state.isListView, false);
      expect(state.selectedLocationId, 'kawah_ijen');

      expect(state.currentUserEntry.isCurrentUser, true);
      expect(state.currentUserEntry.name, 'Kamu');
      expect(state.currentUserEntry.rank, 18);
      expect(state.currentUserEntry.keysCount, 0);
      expect(state.currentUserEntry.claimedAt, isNull);

      final zeroKeyEntries =
          state.leaderboard.where((e) => e.keysCount == 0).toList();
      for (final entry in zeroKeyEntries) {
        expect(entry.claimedAt, isNull);
      }

      expect(state.leaderboard.first.rank, 1);
      expect(state.leaderboard.first.name, 'Nadira Putri');
      expect(state.leaderboard.first.keysCount, 1);
      expect(state.leaderboard.first.claimedAt, isNotNull);
    });

    test('toggles and sets view mode between carousel and list', () {
      final vm = container.read(eventViewModelProvider.notifier);

      expect(container.read(eventViewModelProvider).isListView, false);

      vm.toggleViewMode();
      expect(container.read(eventViewModelProvider).isListView, true);

      vm.toggleViewMode();
      expect(container.read(eventViewModelProvider).isListView, false);

      vm.setViewMode(isListView: true);
      expect(container.read(eventViewModelProvider).isListView, true);
    });

    test('updates selectedLocationId correctly', () {
      final vm = container.read(eventViewModelProvider.notifier);

      vm.selectLocation('candi_borobudur');
      expect(
          container.read(eventViewModelProvider).selectedLocationId, 'candi_borobudur');
      expect(
          container.read(eventViewModelProvider).selectedLocation.name, 'Candi Borobudur');
      expect(container.read(eventViewModelProvider).selectedLocationIndex, 2);
    });

    test('returns alreadyClaimed when claiming the same location again', () {
      final vm = container.read(eventViewModelProvider.notifier);

      final firstClaim = vm.validateCode('kawah_ijen', 'PULANG');
      expect(firstClaim.status, EventValidationStatus.success);
      expect(firstClaim.isSuccess, true);

      final secondClaim = vm.validateCode('kawah_ijen', 'IJEN01');
      expect(secondClaim.status, EventValidationStatus.alreadyClaimed);
      expect(secondClaim.isSuccess, false);
      expect(secondClaim.keysAwarded, 0);
      expect(secondClaim.message, 'Kamu sudah memperoleh kunci pos Kawah Ijen.');
    });

    test('returns invalidCode when secret code does not match location', () {
      final vm = container.read(eventViewModelProvider.notifier);

      final result = vm.validateCode('kawah_ijen', 'SALAH12');
      expect(result.status, EventValidationStatus.invalidCode);
      expect(result.isSuccess, false);
    });

    test('returns outOfRange when using special simulation codes', () {
      final vm = container.read(eventViewModelProvider.notifier);

      final result1 = vm.validateCode('kawah_ijen', 'OUTLOC');
      expect(result1.status, EventValidationStatus.outOfRange);

      final result2 = vm.validateCode('kawah_ijen', 'kabut0');
      expect(result2.status, EventValidationStatus.outOfRange);
    });

    test('successfully claims Kawah Ijen with PULANG and recalculates user rank to #2', () {
      final vm = container.read(eventViewModelProvider.notifier);

      final result = vm.validateCode('kawah_ijen', 'PULANG');
      expect(result.status, EventValidationStatus.success);
      expect(result.isSuccess, true);
      expect(result.keysAwarded, 1);

      final state = container.read(eventViewModelProvider);
      final ijen = state.locations.firstWhere((l) => l.id == 'kawah_ijen');
      expect(ijen.status, EventKeyStatus.claimed);

      expect(state.currentUserEntry.keysCount, 1);
      expect(state.currentUserEntry.locationsCompleted, 1);
      expect(state.currentUserEntry.rank, 2);

      expect(state.leaderboard[0].name, 'Nadira Putri');
      expect(state.leaderboard[0].rank, 1);
      expect(state.leaderboard[1].name, 'Kamu');
      expect(state.leaderboard[1].rank, 2);
      expect(state.leaderboard[2].name, 'Dimas Arga');
      expect(state.leaderboard[2].rank, 3);
    });

    test('successfully simulates QR scan for Kawah Ijen using primary code IJEN01', () {
      final vm = container.read(eventViewModelProvider.notifier);

      final result = vm.simulateQrScan('kawah_ijen');
      expect(result.status, EventValidationStatus.success);
      expect(result.isSuccess, true);
      expect(result.keysAwarded, 1);
      expect(result.message, 'Selamat! Kamu berhasil memperoleh 1 kunci di Kawah Ijen.');

      final state = container.read(eventViewModelProvider);
      expect(state.currentUserEntry.keysCount, 1);
      expect(state.currentUserEntry.rank, 2);
    });

    test('prevents double-click execution during validation', () {
      final vm = container.read(eventViewModelProvider.notifier);

      expect(container.read(eventViewModelProvider).isValidating, false);

      final firstClaim = vm.validateCode('kawah_ijen', 'IJEN01');
      expect(firstClaim.status, EventValidationStatus.success);

      final duplicateClaim = vm.validateCode('kawah_ijen', 'IJEN01');
      expect(duplicateClaim.status, EventValidationStatus.alreadyClaimed);
    });

    test('successfully claims all 3 keys sequentially and updates rank and completion duration', () {
      final vm = container.read(eventViewModelProvider.notifier);

      final firstClaim = vm.validateCode('kawah_ijen', 'PULANG');
      expect(firstClaim.status, EventValidationStatus.success);
      expect(container.read(eventViewModelProvider).currentUserEntry.rank, 2);
      expect(container.read(eventViewModelProvider).currentUserEntry.keysCount, 1);

      final secondClaim = vm.validateCode('ranu_kumbolo', 'KUMBOLO1');
      expect(secondClaim.status, EventValidationStatus.success);
      expect(container.read(eventViewModelProvider).currentUserEntry.rank, 1);
      expect(container.read(eventViewModelProvider).currentUserEntry.keysCount, 2);

      final thirdClaim = vm.validateCode('candi_borobudur', 'BORO03');
      expect(thirdClaim.status, EventValidationStatus.success);
      final finalUser = container.read(eventViewModelProvider).currentUserEntry;
      expect(finalUser.rank, 1);
      expect(finalUser.keysCount, 3);
      expect(finalUser.completionDuration, isNotNull);
      expect(finalUser.claimedKeyTimes.length, 3);
    });

    test('resolves tie-breaks correctly for 3 keys: shorter duration wins and earlier third key claim wins', () {
      final repo = container.read(eventRepositoryProvider);
      final base = DateTime(2026, 10, 11, 8, 0, 0);

      final runnerA = EventLeaderboardEntry(
        rank: 1,
        name: 'Runner A',
        initials: 'RA',
        keysCount: 3,
        locationsCompleted: 3,
        claimedKeyTimes: [
          base,
          base.add(const Duration(minutes: 30)),
          base.add(const Duration(hours: 2)),
        ],
      );

      final runnerB = EventLeaderboardEntry(
        rank: 2,
        name: 'Runner B',
        initials: 'RB',
        keysCount: 3,
        locationsCompleted: 3,
        claimedKeyTimes: [
          base,
          base.add(const Duration(minutes: 45)),
          base.add(const Duration(hours: 3)),
        ],
      );

      repo.setLeaderboardForTesting([runnerB, runnerA]);
      var board = repo.getLeaderboard();
      expect(board[0].name, 'Runner A');
      expect(board[0].rank, 1);
      expect(board[1].name, 'Runner B');
      expect(board[1].rank, 2);

      final runnerC = EventLeaderboardEntry(
        rank: 3,
        name: 'Runner C',
        initials: 'RC',
        keysCount: 3,
        locationsCompleted: 3,
        claimedKeyTimes: [
          base.add(const Duration(hours: 1)),
          base.add(const Duration(hours: 2)),
          base.add(const Duration(hours: 3)),
        ],
      );

      repo.setLeaderboardForTesting([runnerC, runnerA]);
      board = repo.getLeaderboard();
      expect(board[0].name, 'Runner A');
      expect(board[1].name, 'Runner C');
    });

    test('handles bonus XP claiming logic correctly including winner role', () {
      final repo = container.read(eventRepositoryProvider);
      final vm = container.read(eventViewModelProvider.notifier);

      final earlyAttempt = vm.claimEventXpBonus();
      expect(earlyAttempt.isSuccess, false);
      expect(earlyAttempt.message, contains('Event belum selesai'));

      vm.validateCode('kawah_ijen', 'PULANG');
      vm.validateCode('ranu_kumbolo', 'KUMBOLO1');
      vm.validateCode('candi_borobudur', 'BORO03');

      repo.setEventStatusForTesting(EventStatus.completed);

      final winnerClaim = vm.claimEventXpBonus();
      expect(winnerClaim.isSuccess, true);
      expect(winnerClaim.xpAwarded, 500);
      expect(winnerClaim.role, EventParticipantRole.winner);

      final duplicateAttempt = vm.claimEventXpBonus();
      expect(duplicateAttempt.isSuccess, false);
      expect(duplicateAttempt.message, contains('sudah pernah diklaim'));
    });
  });

  group('EventView UI Tests', () {
    testWidgets('renders EventView Carousel mode by default and toggles to List mode',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('JEJAK NUSANTARA · BABAK 01'), findsOneWidget);
      expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
      expect(find.text('GESER UNTUK JELAJAH'), findsOneWidget);
      expect(find.text('SCAN CODE'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Klasemen'), findsOneWidget);
      expect(find.text('Peringkat 18'), findsOneWidget);
      expect(find.text('0 Kunci · 0/3 Titik Babak 01'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.view_carousel_rounded));
      await tester.pumpAndSettle();

      expect(find.text('GESER UNTUK JELAJAH'), findsOneWidget);
    });

    testWidgets('opens EventClueSheet when Clue button is tapped',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('3 Clue'), findsWidgets);

      await tester.tap(find.text('3 Clue').first);
      await tester.pumpAndSettle();

      expect(find.text('PETUNJUK KODE RAHASIA'), findsOneWidget);
      expect(find.text('Titik Acuan Landmark'), findsOneWidget);
      expect(find.text('Posisi QR Fisik'), findsOneWidget);
      expect(find.text('Waktu Terbaik'), findsOneWidget);
    });

    testWidgets('renders EventView on narrow 360dp width screen without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Berburu Cahaya Timur'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Klasemen'), findsOneWidget);
    });

    testWidgets('openEventView navigates from HomeEventBannerWidget to EventView',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => HomeEventBannerWidget(
                  onAction: () => openEventView(context),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lanjutkan Event'), findsOneWidget);

      await tester.tap(find.text('Lanjutkan Event'));
      await tester.pumpAndSettle();

      expect(find.text('JEJAK NUSANTARA · BABAK 01'), findsOneWidget);
      expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
    });

    testWidgets('tapping SCAN on EventView opens EventScannerView',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('SCAN CODE'));
      await tester.pumpAndSettle();

      expect(find.byType(EventScannerView), findsOneWidget);
      expect(find.text('Validasi QR Code Sekarang'), findsOneWidget);
      expect(find.text('Kode Manual'), findsOneWidget);
    });
  });

  group('EventScannerView UI Tests', () {
    testWidgets('renders EventScannerView layout, location card, and simulates QR scan',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventScannerView(locationId: 'kawah_ijen'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kawah Ijen'), findsOneWidget);
      expect(find.text('Kunci Tersedia'), findsOneWidget);
      expect(find.text('3 Clue'), findsOneWidget);
      expect(find.text('Kode Manual'), findsOneWidget);
      expect(find.text('Validasi QR Code Sekarang'), findsOneWidget);
      expect(find.text('Arahkan kamera ke stiker QR Code di lokasi'),
          findsOneWidget);

      await tester.tap(find.text('Validasi QR Code Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Kunci Berhasil Diperoleh!'), findsOneWidget);
      expect(find.text('Kunci 1 dari 3 diperoleh'), findsOneWidget);
      expect(find.text('Lihat Papan Peringkat'), findsOneWidget);
      expect(find.text('Lanjutkan Penjelajahan'), findsOneWidget);
    });

    testWidgets('opens EventManualCodeDialog and validates manual code OUTLOC',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventScannerView(locationId: 'kawah_ijen'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kode Manual'));
      await tester.pumpAndSettle();

      expect(find.byType(EventManualCodeDialog), findsOneWidget);
      expect(find.text('Input Kode Manual'), findsOneWidget);
      expect(find.text('Kode 6 Digit'), findsOneWidget);
      expect(find.text('0/6 Terisi'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'OUTLOC');
      await tester.pumpAndSettle();

      expect(find.text('6/6 Terisi'), findsOneWidget);

      await tester.tap(find.text('Verifikasi Kode'));
      await tester.pumpAndSettle();

      expect(find.text('Di Luar Radius Pos'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
    });

    testWidgets('renders EventScannerView on narrow 360dp width screen without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventScannerView(locationId: 'candi_borobudur'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Candi Borobudur'), findsOneWidget);
      expect(find.text('Validasi QR Code Sekarang'), findsOneWidget);
    });

    testWidgets('renders EventManualCodeDialog with keyboard insets without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: EventManualCodeDialog(locationName: 'Kawah Ijen'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Input Kode Manual'), findsOneWidget);
      expect(find.text('Verifikasi Kode'), findsOneWidget);
    });
  });
}
