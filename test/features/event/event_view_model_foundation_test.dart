import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/features/event/domain/models/event_leaderboard_entry.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/domain/models/event_validation_result.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';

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

      final zeroKeyEntries = state.leaderboard
          .where((e) => e.keysCount == 0)
          .toList();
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
        container.read(eventViewModelProvider).selectedLocationId,
        'candi_borobudur',
      );
      expect(
        container.read(eventViewModelProvider).selectedLocation.name,
        'Candi Borobudur',
      );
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
      expect(
        secondClaim.message,
        'Kamu sudah memperoleh kunci pos Kawah Ijen.',
      );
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

    test(
      'successfully simulates QR scan for Kawah Ijen using primary code IJEN01',
      () {
        final vm = container.read(eventViewModelProvider.notifier);

        final result = vm.simulateQrScan('kawah_ijen');
        expect(result.status, EventValidationStatus.success);
        expect(result.isSuccess, true);
        expect(result.keysAwarded, 1);
        expect(
          result.message,
          'Selamat! Kamu berhasil memperoleh 1 kunci di Kawah Ijen.',
        );

        final state = container.read(eventViewModelProvider);
        expect(state.currentUserEntry.keysCount, 1);
        expect(state.currentUserEntry.rank, 2);
      },
    );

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
      expect(
        container.read(eventViewModelProvider).currentUserEntry.keysCount,
        1,
      );

      final secondClaim = vm.validateCode('ranu_kumbolo', 'KUMBOLO1');
      expect(secondClaim.status, EventValidationStatus.success);
      expect(container.read(eventViewModelProvider).currentUserEntry.rank, 1);
      expect(
        container.read(eventViewModelProvider).currentUserEntry.keysCount,
        2,
      );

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

    test(
      'forms participant role (+100 XP) from failed scan attempt without keys',
      () {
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
      },
    );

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
}
