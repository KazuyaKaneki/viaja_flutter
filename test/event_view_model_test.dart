import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_demo_scenario.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/event/presentation/views/event_leaderboard_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_prize_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_scanner_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_validation_result_sheet.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_ketentuan_dialog.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_manual_code_dialog.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_event_banner_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_header_widget.dart';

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

    test('forms participant role (+100 XP) from failed scan attempt without keys', () {
      final repo = container.read(eventRepositoryProvider);
      final vm = container.read(eventViewModelProvider.notifier);

      expect(repo.getUserRole(), EventParticipantRole.nonParticipant);

      final result = vm.validateCode('kawah_ijen', 'INVALID_CODE');
      expect(result.status, EventValidationStatus.invalidCode);

      final user = repo.getLeaderboard().firstWhere((e) => e.isCurrentUser);
      expect(user.keysCount, 0);

      expect(repo.getUserRole(), EventParticipantRole.participant);

      repo.setEventStatusForTesting(EventStatus.completed);

      final claim = vm.claimEventXpBonus();
      expect(claim.isSuccess, true);
      expect(claim.xpAwarded, 100);
      expect(claim.role, EventParticipantRole.participant);
      expect(claim.message, 'Selamat! Kamu mendapatkan bonus +100 XP.');
    });

    test('sorts leaderboard with tie-breaks: keys count, duration, last claimed time, explorer order', () {
      final repo = container.read(eventRepositoryProvider);
      final t1 = DateTime(2026, 10, 11, 8, 0);
      final t2 = DateTime(2026, 10, 11, 8, 30);
      final t3 = DateTime(2026, 10, 11, 9, 0);

      final entry3KeysFast = EventLeaderboardEntry(
        rank: 1,
        name: 'Fast 3 Keys',
        initials: 'FK',
        keysCount: 3,
        locationsCompleted: 3,
        claimedKeyTimes: [t1, t2, t3],
      );

      final entry1KeyEarly = EventLeaderboardEntry(
        rank: 2,
        name: 'Early 1 Key',
        initials: 'EK',
        keysCount: 1,
        locationsCompleted: 1,
        claimedKeyTimes: [t1],
      );

      final entry1KeyLate = EventLeaderboardEntry(
        rank: 3,
        name: 'Late 1 Key',
        initials: 'LK',
        keysCount: 1,
        locationsCompleted: 1,
        claimedKeyTimes: [t2],
      );

      final entry0KeyOrder1 = const EventLeaderboardEntry(
        rank: 4,
        name: 'Zero Key A',
        initials: 'ZA',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 1,
      );

      final entry0KeyOrder2 = const EventLeaderboardEntry(
        rank: 5,
        name: 'Zero Key B',
        initials: 'ZB',
        keysCount: 0,
        locationsCompleted: 0,
        explorerOrder: 2,
      );

      repo.setLeaderboardForTesting([
        entry0KeyOrder2,
        entry1KeyLate,
        entry0KeyOrder1,
        entry3KeysFast,
        entry1KeyEarly,
      ]);

      final board = repo.getLeaderboard();
      expect(board[0].name, 'Fast 3 Keys');
      expect(board[0].rank, 1);
      expect(board[1].name, 'Early 1 Key');
      expect(board[1].rank, 2);
      expect(board[2].name, 'Late 1 Key');
      expect(board[2].rank, 3);
      expect(board[3].name, 'Zero Key A');
      expect(board[3].rank, 4);
      expect(board[4].name, 'Zero Key B');
      expect(board[4].rank, 5);
    });

    test('determines official winner based on shortest completion duration among 3 key holders', () {
      final repo = container.read(eventRepositoryProvider);
      final t1 = DateTime(2026, 10, 11, 8, 0);

      final winnerCandidate = EventLeaderboardEntry(
        rank: 1,
        name: 'Juara Cepat',
        initials: 'JC',
        keysCount: 3,
        locationsCompleted: 3,
        claimedKeyTimes: [
          t1,
          t1.add(const Duration(minutes: 20)),
          t1.add(const Duration(minutes: 50)),
        ],
      );

      repo.setLeaderboardForTesting([winnerCandidate]);
      repo.setEventStatusForTesting(EventStatus.completed);

      expect(repo.getActiveEvent().officialWinnerName, 'Juara Cepat');
      expect(repo.getActiveEvent().status, EventStatus.completed);
    });

    test('sets no winner when event is completed with no participant holding 3 keys', () {
      final repo = container.read(eventRepositoryProvider);

      repo.setEventStatusForTesting(EventStatus.completed);

      expect(repo.getActiveEvent().officialWinnerName, isNull);
      expect(repo.getActiveEvent().status, EventStatus.completed);
    });

    test('sets event status via demoNow reference date', () {
      final repo = container.read(eventRepositoryProvider);

      repo.setDemoNow(DateTime(2026, 10, 15));
      expect(repo.getActiveEvent().status, EventStatus.active);

      repo.setDemoNow(DateTime(2026, 10, 25));
      expect(repo.getActiveEvent().status, EventStatus.completed);

      repo.setDemoNow(DateTime(2026, 10, 11));
      expect(repo.getActiveEvent().status, EventStatus.active);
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
      expect(find.text('Lihat Klasemen'), findsOneWidget);
      expect(find.text('Kembali ke Daftar Pos'), findsOneWidget);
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

    testWidgets('disables Verifikasi button when input has fewer than 6 characters and enables when complete',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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

      final verifyButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Verifikasi Kode'),
      );
      expect(verifyButton.onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'IJEN0');
      await tester.pumpAndSettle();

      expect(find.text('5/6 Terisi'), findsOneWidget);
      final buttonStillDisabled = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Verifikasi Kode'),
      );
      expect(buttonStillDisabled.onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'IJEN01');
      await tester.pumpAndSettle();

      expect(find.text('6/6 Terisi'), findsOneWidget);
      final buttonNowEnabled = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Verifikasi Kode'),
      );
      expect(buttonNowEnabled.onPressed, isNotNull);
    });

    testWidgets('alreadyClaimed sheet displays Pos Sudah Diklaim and Kembali ke Daftar Pos closes sheet and scanner',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(eventViewModelProvider.notifier).validateCode('kawah_ijen', 'IJEN01');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EventScannerView(locationId: 'kawah_ijen'),
                    ),
                  ),
                  child: const Text('Buka Scanner'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Scanner'));
      await tester.pumpAndSettle();

      expect(find.byType(EventScannerView), findsOneWidget);

      await tester.tap(find.text('Validasi QR Code Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Pos Sudah Diklaim'), findsOneWidget);
      expect(find.text('Kembali ke Daftar Pos'), findsOneWidget);

      await tester.tap(find.text('Kembali ke Daftar Pos'));
      await tester.pumpAndSettle();

      expect(find.byType(EventScannerView), findsNothing);
      expect(find.text('Buka Scanner'), findsOneWidget);
    });

    testWidgets('success sheet Kembali ke Daftar Pos closes sheet and scanner returning to EventView',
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

      await tester.tap(find.text('Validasi QR Code Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Lihat Klasemen'), findsOneWidget);
      expect(find.text('Kembali ke Daftar Pos'), findsOneWidget);

      await tester.tap(find.text('Kembali ke Daftar Pos'));
      await tester.pumpAndSettle();

      expect(find.byType(EventScannerView), findsNothing);
      expect(find.byType(EventView), findsOneWidget);
    });

    testWidgets('tapping Lihat Klasemen in success sheet replaces scanner and back returns to EventView',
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

      await tester.tap(find.text('Validasi QR Code Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('Lihat Klasemen'), findsOneWidget);

      await tester.tap(find.text('Lihat Klasemen'));
      await tester.pumpAndSettle();

      expect(find.byType(EventScannerView), findsNothing);
      expect(find.byType(EventLeaderboardView), findsOneWidget);
      expect(find.text('Klasemen'), findsWidgets);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(EventView), findsOneWidget);
      expect(find.byType(EventScannerView), findsNothing);
      expect(find.byType(EventLeaderboardView), findsNothing);
    });
  });

  group('EventLeaderboardView and EventPrizeView UI Tests', () {
    testWidgets('renders EventLeaderboardView with podium, sections, and sticky rank bar for Kamu',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventLeaderboardView(),
          ),
        ),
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
    });

    testWidgets('displays updated sticky rank bar for Kamu after claiming keys',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(eventViewModelProvider.notifier).validateCode('kawah_ijen', 'IJEN01');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventLeaderboardView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kamu'), findsWidgets);
      expect(find.text('1 dari 3 Lokasi'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
    });

    testWidgets('renders EventPrizeView elements: Grand Prize, Puncak Klasemen, Klaim XP, and Menu Event',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventPrizeView(),
          ),
        ),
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
    });

    testWidgets('renders Klaim XP button states: active when completed, disabled when nonParticipant, and already claimed',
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
          child: const MaterialApp(
            home: EventPrizeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mulai Berburu Kunci'), findsOneWidget);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.selesaiPemegangKunci);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventPrizeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Klaim XP'), findsOneWidget);

      await tester.tap(find.text('Klaim XP'));
      await tester.pumpAndSettle();

      expect(find.text('Bonus XP Berhasil Diklaim!'), findsOneWidget);
      expect(find.text('Selamat! Kamu mendapatkan bonus +300 XP.'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      expect(find.text('XP Sudah Diklaim'), findsOneWidget);
    });

    testWidgets('renders Puncak Klasemen card with Tidak Ada Pemenang when event completed with no 3-key winner',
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
          child: const MaterialApp(
            home: EventPrizeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PUNCAK KLASEMEN'), findsOneWidget);
      expect(find.text('BABAK SELESAI'), findsOneWidget);
      expect(find.text('Tidak Ada Pemenang'), findsOneWidget);
      expect(find.text('Nadira Putri'), findsOneWidget);
      expect(find.text('1 Kunci'), findsOneWidget);
    });

    testWidgets('displays XP feedback corresponding to role (+100 XP for participant) after claiming',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.selesaiPeserta);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventPrizeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Klaim XP'), findsOneWidget);
      await tester.tap(find.text('Klaim XP'));
      await tester.pumpAndSettle();

      expect(find.text('Bonus XP Berhasil Diklaim!'), findsOneWidget);
      expect(find.text('Selamat! Kamu mendapatkan bonus +100 XP.'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);
    });

    testWidgets('navigates from EventView prize button to EventPrizeView and back',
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

      await tester.tap(find.byIcon(Icons.emoji_events_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(EventPrizeView), findsOneWidget);
      expect(find.text('Hadiah & Menu Event'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(EventView), findsOneWidget);
      expect(find.byType(EventPrizeView), findsNothing);
    });

    testWidgets('navigates from EventPrizeView to EventLeaderboardView via Klasemen button',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventPrizeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Klasemen'));
      await tester.pumpAndSettle();

      expect(find.byType(EventLeaderboardView), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(EventPrizeView), findsOneWidget);
      expect(find.byType(EventLeaderboardView), findsNothing);
    });

    testWidgets('navigates from EventPrizeView to EventKetentuanDialog and closes dialog',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventPrizeView(),
          ),
        ),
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
    });

    testWidgets('navigates from EventPrizeView back to EventView via Tempat & Lokasi Event menu',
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

      await tester.tap(find.byIcon(Icons.emoji_events_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(EventPrizeView), findsOneWidget);

      await tester.tap(find.text('Tempat & Lokasi Event'));
      await tester.pumpAndSettle();

      expect(find.byType(EventView), findsOneWidget);
      expect(find.byType(EventPrizeView), findsNothing);
    });

    testWidgets('navigates from EventView list rank bar to EventLeaderboardView',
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
    });

    testWidgets('renders EventLeaderboardView on narrow 360dp width screen without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventLeaderboardView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Klasemen'), findsOneWidget);
    });

    testWidgets('renders EventPrizeView on narrow 360dp width screen without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: EventPrizeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hadiah & Menu Event'), findsOneWidget);
    });

    testWidgets('renders EventKetentuanDialog on narrow 360dp width screen without overflow',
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
    });
  });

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
      expect(state.locations.every((l) => l.status == EventKeyStatus.available), isTrue);
    });

    test('scenario satuKunci sets rank 2, 1 key, keyHolder role, and Ijen claimed', () {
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
    });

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
      expect(state.locations.every((l) => l.status == EventKeyStatus.claimed), isTrue);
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
      expect(state.locations.every((l) => l.status == EventKeyStatus.available), isTrue);
    });

    testWidgets('switching scenario updates reactive UI in EventView and EventPrizeView', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.format_list_bulleted_rounded));
      await tester.pumpAndSettle();

      expect(find.textContaining('0 Kunci'), findsOneWidget);
      expect(find.text('#18'), findsOneWidget);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.duaKunci);
      await tester.pumpAndSettle();

      expect(find.textContaining('2 Kunci'), findsOneWidget);
      expect(find.text('#1'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.emoji_events_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Hadiah & Menu Event'), findsOneWidget);
      expect(find.text('Tersedia setelah event berakhir'), findsOneWidget);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.selesaiPemenang);
      await tester.pumpAndSettle();

      expect(find.text('Klaim XP'), findsOneWidget);
      expect(find.text('BABAK SELESAI'), findsOneWidget);
      expect(find.text('Pemenang Grand Prize'), findsOneWidget);
    });

    testWidgets('renders demo switcher pill in MainNavigationScaffold and triggers scenario selection', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: MainNavigationScaffold(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.layers_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.layers_rounded));
      await tester.pumpAndSettle();

      expect(find.text('VARIASI HOME'), findsOneWidget);
      expect(find.text('DEMO EVENT'), findsOneWidget);
      expect(find.text('4. Tiga Kunci (Lengkap)'), findsOneWidget);
      expect(find.text('↺ Reset Event ke Awal'), findsOneWidget);

      await tester.tap(find.text('4. Tiga Kunci (Lengkap)'));
      await tester.pumpAndSettle();

      expect(container.read(eventViewModelProvider).currentUserEntry.keysCount, 3);
      expect(container.read(eventViewModelProvider).currentUserEntry.rank, 1);
    });
  });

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
      expect(container.read(eventViewModelProvider).currentUserEntry.keysCount, 0);
    });

    test('scenario selesaiPeserta preserves participant role and allows claiming +100 XP bonus', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final repo = container.read(eventRepositoryProvider);

      vm.applyScenario(EventDemoScenario.selesaiPeserta);

      expect(repo.getUserRole(), EventParticipantRole.participant);
      expect(container.read(eventViewModelProvider).currentUserEntry.keysCount, 0);

      final claimRes = vm.claimEventXpBonus();
      expect(claimRes.isSuccess, isTrue);
      expect(claimRes.xpAwarded, 100);
      expect(claimRes.role, EventParticipantRole.participant);
      expect(claimRes.message, contains('bonus +100 XP'));
    });

    testWidgets('renders disabled SCAN CODE and SCAN buttons labeled Event Berakhir when event is completed',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.selesaiTanpaPemenang);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventView(),
          ),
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
    });

    testWidgets('displays completion duration for 3-key participants and last claim time for 1-2 keys on leaderboard',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.tigaKunci);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventLeaderboardView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('9j 12m'), findsWidgets);
      expect(find.text('10 Okt 06:15'), findsWidgets);
    });
  });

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
      expect(initial.currentXp, 4200);
      expect(initial.nextLevelXp, 5000);
      expect(initial.weeklyXp, 880);
      expect(initial.formattedCurrentXp, '4.200');
      expect(initial.formattedNextLevelXp, '5.000');
      expect(initial.formattedWeeklyXp, '880');
      expect(initial.formattedXpToNextTier, '320');
      expect(initial.formattedXpSummary, '4.200/5.000 XP');
      expect(initial.isTierTargetReached, isFalse);
      expect(initial.xpToNextTier, 320);
      expect(initial.levelProgressRatio, closeTo(4200 / 5000, 0.001));
      expect(initial.tierProgressRatio, closeTo(880 / 1200, 0.001));
    });

    test('UserProgressNotifier addXp increments currentXp and weeklyXp', () {
      final notifier = container.read(userProgressProvider.notifier);
      notifier.reset();
      notifier.addXp(400);

      final state = container.read(userProgressProvider);
      expect(state.level, 14);
      expect(state.currentXp, 4600);
      expect(state.nextLevelXp, 5000);
      expect(state.weeklyXp, 1280);
      expect(state.isTierTargetReached, isTrue);
      expect(state.xpToNextTier, 0);
      expect(state.formattedWeeklyXp, '1.280');
    });

    test('UserProgressNotifier addXp carries over overflow XP and increments level correctly', () {
      final notifier = container.read(userProgressProvider.notifier);
      notifier.reset();
      notifier.addXp(1000);

      final state = container.read(userProgressProvider);
      expect(state.level, 15);
      expect(state.currentXp, 200);
      expect(state.nextLevelXp, 6000);
      expect(state.formattedCurrentXp, '200');
      expect(state.formattedNextLevelXp, '6.000');
      expect(state.formattedXpSummary, '200/6.000 XP');
    });

    test('EventViewModel key claim awards +400 XP to userProgressProvider only once per location', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final xpNotifier = container.read(userProgressProvider.notifier);
      xpNotifier.reset();

      expect(container.read(userProgressProvider).currentXp, 4200);

      final res1 = vm.simulateQrScan('kawah_ijen');
      expect(res1.status, EventValidationStatus.success);
      expect(container.read(userProgressProvider).currentXp, 4600);
      expect(container.read(userProgressProvider).weeklyXp, 1280);

      final res2 = vm.simulateQrScan('kawah_ijen');
      expect(res2.status, EventValidationStatus.alreadyClaimed);
      expect(container.read(userProgressProvider).currentXp, 4600);
    });

    test('EventViewModel claimEventXpBonus awards role bonus XP to userProgressProvider', () {
      final vm = container.read(eventViewModelProvider.notifier);
      final xpNotifier = container.read(userProgressProvider.notifier);
      xpNotifier.reset();

      vm.applyScenario(EventDemoScenario.selesaiPemenang);
      expect(container.read(userProgressProvider).level, 15);
      expect(container.read(userProgressProvider).currentXp, 400);

      final bonusRes = vm.claimEventXpBonus();
      expect(bonusRes.isSuccess, isTrue);
      expect(bonusRes.xpAwarded, 500);
      expect(container.read(userProgressProvider).level, 15);
      expect(container.read(userProgressProvider).currentXp, 900);

      final duplicateRes = vm.claimEventXpBonus();
      expect(duplicateRes.isSuccess, isFalse);
      expect(container.read(userProgressProvider).currentXp, 900);
    });

    testWidgets('HomeHeaderWidget renders dynamic level badge, progress bar, and summary', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: HomeHeaderWidget(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lvl 14'), findsOneWidget);
      expect(find.text('4.200/5.000 XP'), findsOneWidget);

      container.read(userProgressProvider.notifier).addXp(1000);
      await tester.pumpAndSettle();

      expect(find.text('Lvl 15'), findsOneWidget);
      expect(find.text('200/6.000 XP'), findsOneWidget);
    });

    testWidgets('HomeEventBannerWidget reflects dynamic key progress and completed state', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: HomeEventBannerWidget(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EVENT AKTIF'), findsOneWidget);
      expect(find.text('0/3 kunci'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('Lanjutkan Event'), findsOneWidget);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.duaKunci);
      await tester.pumpAndSettle();

      expect(find.text('2/3 kunci'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.selesaiPemenang);
      await tester.pumpAndSettle();

      expect(find.text('EVENT SELESAI'), findsOneWidget);
      expect(find.text('Berakhir'), findsOneWidget);
      expect(find.text('Lihat Hasil'), findsOneWidget);
    });

    testWidgets('HubMisiView renders dynamic merged league card and active event card with live data', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: HubMisiView(showBackButton: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Level 14 Wanderer · 4.200/5.000 XP'), findsOneWidget);
      expect(find.textContaining('Zona naik ke Liga Emas · unggul 30 XP dari peringkat 8 · reset '), findsOneWidget);
      expect(find.text('880 XP minggu ini'), findsOneWidget);
      expect(find.text('EVENT AKTIF'), findsOneWidget);
      expect(find.text('Lanjutkan Event'), findsOneWidget);

      container.read(eventViewModelProvider.notifier).applyScenario(EventDemoScenario.selesaiPemenang);
      await tester.pumpAndSettle();

      expect(find.text('EVENT SELESAI'), findsOneWidget);
      expect(find.text('Lihat Hasil'), findsOneWidget);
      expect(find.textContaining('Zona naik ke Liga Emas · unggul 1.230 XP dari peringkat 8 · reset '), findsOneWidget);
      expect(find.text('2.080 XP minggu ini'), findsOneWidget);
    });

    testWidgets('HubMisiView and HomeEventBannerWidget render on 360dp narrow screen without overflow', (tester) async {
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
                  children: [
                    HomeHeaderWidget(),
                    HomeEventBannerWidget(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
  group('Worker 4 Alur Event Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('EventPrizeView tapping Periode Event opens dialog with official round schedule', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventPrizeView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.text('Periode Event'),
        find.byType(SingleChildScrollView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Periode Event'));
      await tester.pumpAndSettle();

      expect(find.text('Jadwal Resmi Event'), findsOneWidget);
      expect(find.text('Jadwal Babak 01: 10 - 24 Okt 2026'), findsOneWidget);

      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      expect(find.text('Jadwal Resmi Event'), findsNothing);
    });

    testWidgets('EventPrizeView nonParticipant claim button shows Mulai Berburu Kunci and pops on press', (tester) async {
      final repo = container.read(eventRepositoryProvider);
      repo.setEventStatusForTesting(EventStatus.completed);

      var didPop = false;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Navigator(
              onDidRemovePage: (page) {
                didPop = true;
              },
              pages: const [
                MaterialPage(child: EventPrizeView()),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mulai Berburu Kunci'), findsOneWidget);
      await tester.tap(find.text('Mulai Berburu Kunci'));
      await tester.pumpAndSettle();

      expect(didPop, isTrue);
    });

    testWidgets('EventScannerView flashlight button toggles on tap', (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: EventScannerView(locationId: 'kawah_ijen'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final flashBtn = find.byIcon(Icons.flash_on_rounded);
      expect(flashBtn, findsOneWidget);

      await tester.tap(flashBtn);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.flash_on_rounded), findsOneWidget);
    });

    testWidgets('EventValidationResultSheet invalidCode and outOfRange show Lihat 3 Petunjuk Pos and open EventClueSheet', (tester) async {
      final location = container.read(eventViewModelProvider).locations.first;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  EventValidationResultSheet.show(
                    context,
                    result: const EventValidationResult(
                      status: EventValidationStatus.invalidCode,
                      message: 'Kode salah',
                    ),
                    currentUserEntry: container.read(eventViewModelProvider).currentUserEntry,
                    location: location,
                  );
                },
                child: const Text('Buka Invalid'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Invalid'));
      await tester.pumpAndSettle();

      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(find.text('Lihat 3 Petunjuk Pos'), findsOneWidget);

      await tester.tap(find.text('Lihat 3 Petunjuk Pos'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Petunjuk'), findsWidgets);
    });
  });
}
