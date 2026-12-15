import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/widgets/hub_misi_hero_cards.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/presentation/view_models/journey_view_model.dart';
import 'package:viaja_app/features/journey/presentation/views/journey_view.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';
import 'package:viaja_app/features/streak/presentation/views/streak_view.dart';
import 'package:viaja_app/features/streak/presentation/widgets/animated_streak_flame.dart';

class _FakeJourneyViewModel extends JourneyViewModel {
  final JourneyState fakeState;

  _FakeJourneyViewModel(this.fakeState);

  @override
  JourneyState build() => fakeState;
}

JourneyState _populatedJourneyState() {
  final today = DateTime(2026, 12, 2); // Rabu
  final weekDays = [
    JourneyDayDistance(
      date: today.subtract(const Duration(days: 6)),
      label: 'Kam',
      km: 0,
      isToday: false,
    ),
    JourneyDayDistance(
      date: today.subtract(const Duration(days: 5)),
      label: 'Jum',
      km: 0,
      isToday: false,
    ),
    JourneyDayDistance(
      date: today.subtract(const Duration(days: 4)),
      label: 'Sab',
      km: 0,
      isToday: false,
    ),
    JourneyDayDistance(
      date: today.subtract(const Duration(days: 3)),
      label: 'Min',
      km: 0,
      isToday: false,
    ),
    JourneyDayDistance(
      date: today.subtract(const Duration(days: 2)),
      label: 'Sen',
      km: 0,
      isToday: false,
    ),
    JourneyDayDistance(
      date: today.subtract(const Duration(days: 1)),
      label: 'Sel',
      km: 0,
      isToday: false,
    ),
    JourneyDayDistance(date: today, label: 'Rab', km: 66.8, isToday: true),
  ];

  return JourneyState(
    totalDistanceKm: 3491,
    destinationsVisited: 10,
    provincesExplored: 1,
    checkIns: 7,
    completedMissions: 4,
    monthlyDistanceKm: 66.8,
    weekDays: weekDays,
    visits: const [
      JourneyVisit(
        key: 'candi-borobudur',
        name: 'Candi Borobudur',
        location: 'Magelang, Jawa Tengah',
        dateLabel: '2 Des 2026',
        category: 'Sejarah & Budaya',
        imagePath: 'assets/images/destination_borobudur.png',
        destinationId: 'candi-borobudur',
        distanceFromUserKm: 66.8,
        target: JourneyVisitTarget.detail,
      ),
      JourneyVisit(
        key: 'kota-lama-semarang',
        name: 'Kota Lama Semarang',
        location: 'Semarang, Jawa Tengah',
        dateLabel: '28 Nov 2026',
        category: 'Sejarah & Budaya',
        imagePath: 'assets/images/destination_kotalama.png',
        destinationId: null,
        distanceFromUserKm: 12.4,
        target: JourneyVisitTarget.exploration,
      ),
    ],
    milestones: const [
      JourneyMilestone(km: 1000, reward: '+100 XP'),
      JourneyMilestone(km: 5000, reward: 'Lencana Penjelajah'),
      JourneyMilestone(km: 10000, reward: 'Lencana Nusantara'),
    ],
    comparisons: const [],
  );
}

StreakData _activeStreakData() {
  final today = DateTime(2026, 12, 2);
  return StreakData(
    currentStreak: 1,
    recordStreak: 2,
    activeSince: today,
    lastActiveDate: today,
    activeDays: {today},
    milestones: const [
      StreakMilestone(
        day: 7,
        reward: '+100 XP',
        rewardType: StreakMilestoneRewardType.xp,
      ),
      StreakMilestone(
        day: 14,
        reward: 'Lencana Api Kecil',
        rewardType: StreakMilestoneRewardType.badge,
      ),
      StreakMilestone(
        day: 30,
        reward: 'Lencana Api Abadi',
        rewardType: StreakMilestoneRewardType.badge,
      ),
    ],
    shieldsUsed: 0,
    shieldsOwned: 0,
    shieldCapacity: 3,
    shieldEarnEveryDays: 7,
    dailyXpReward: 20,
  );
}

StreakData _inactiveProtectedStreakData() {
  final yesterday = DateTime(2026, 12, 1);
  return StreakData(
    currentStreak: 5,
    recordStreak: 12,
    activeSince: DateTime(2026, 11, 27),
    lastActiveDate: yesterday,
    activeDays: {
      DateTime(2026, 11, 27),
      DateTime(2026, 11, 28),
      DateTime(2026, 11, 29),
      DateTime(2026, 11, 30),
      yesterday,
    },
    milestones: const [
      StreakMilestone(
        day: 7,
        reward: '+100 XP',
        rewardType: StreakMilestoneRewardType.xp,
      ),
      StreakMilestone(
        day: 14,
        reward: 'Lencana Api Kecil',
        rewardType: StreakMilestoneRewardType.badge,
      ),
      StreakMilestone(
        day: 30,
        reward: 'Lencana Api Abadi',
        rewardType: StreakMilestoneRewardType.badge,
      ),
    ],
    shieldsUsed: 1,
    shieldsOwned: 2,
    shieldCapacity: 3,
    shieldEarnEveryDays: 7,
    dailyXpReward: 20,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void useViewport(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Varian J2 - Jarak Tempuh (Coastal Dial & Timeline)', () {
    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets('renders populated J2 cleanly at ${width.toInt()}px', (
        tester,
      ) async {
        useViewport(tester, Size(width, 2800));
        final container = ProviderContainer(
          overrides: [
            journeyViewModelProvider.overrideWith(
              () => _FakeJourneyViewModel(_populatedJourneyState()),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: JourneyView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Jarak Tempuh'), findsOneWidget);
        expect(find.text('Jejak perjalananmu'), findsOneWidget);
        expect(find.byKey(const ValueKey('journey-hero-total')), findsOneWidget);
        expect(find.text('3.491'), findsOneWidget);
        expect(find.text('km'), findsOneWidget);
        expect(find.text('+66,8 km · 7 hari'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('journey-route-illustration')),
          findsOneWidget,
        );

        expect(find.text('Destinasi'), findsOneWidget);
        expect(find.text('10'), findsOneWidget);
        expect(find.text('Provinsi'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
        expect(find.text('Check-in'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('Misi'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);

        expect(find.text('Target Jarak'), findsOneWidget);
        expect(find.text('3.491 / 5.000 km'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('journey-milestone-1000-reached')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('journey-milestone-5000-current')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('journey-milestone-10000-locked')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('journey-hero-comparison')),
          findsOneWidget,
        );

        expect(find.text('7 Hari Terakhir'), findsOneWidget);
        expect(find.text('66,8 km'), findsOneWidget);
        expect(find.text('Bulan ini: 66,8 km'), findsOneWidget);
        expect(find.text('Rata-rata: 9,5 km'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('journey-bar-Rab-today')),
          findsOneWidget,
        );

        expect(find.text('Destinasi Dikunjungi'), findsOneWidget);
        expect(find.text('2 tempat'), findsOneWidget);
        expect(find.text('Candi Borobudur'), findsOneWidget);
        expect(find.text('Kota Lama Semarang'), findsOneWidget);
        expect(find.text('Jelajahi Destinasi Baru'), findsOneWidget);
      });
    }

    testWidgets('scrolls J2 on 360x740 without overflow', (tester) async {
      useViewport(tester, const Size(360, 740));
      final container = ProviderContainer(
        overrides: [
          journeyViewModelProvider.overrideWith(
            () => _FakeJourneyViewModel(_populatedJourneyState()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: JourneyView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Destinasi Dikunjungi'),
        300,
        scrollable: find.descendant(
          of: find.byKey(const ValueKey('journey-scroll')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Kota Lama Semarang'), findsOneWidget);
    });

    testWidgets('renders empty J2 state cleanly', (tester) async {
      useViewport(tester, const Size(390, 2000));
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: JourneyView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('journey-hero-total')), findsOneWidget);
      expect(find.text('Belum ada target jarak aktif'), findsOneWidget);
      expect(find.text('Belum ada destinasi dikunjungi.'), findsOneWidget);
    });
  });

  group('Varian S2 - Streak (Sunrise Dial & Quest Cards)', () {
    final fixedNow = DateTime(2026, 12, 2, 10, 0);

    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets('renders populated active S2 cleanly at ${width.toInt()}px', (
        tester,
      ) async {
        useViewport(tester, Size(width, 2800));
        final container = ProviderContainer(
          overrides: [
            streakClockProvider.overrideWithValue(() => fixedNow),
            streakRepositoryProvider.overrideWithValue(
              ServerStreakRepository(_activeStreakData()),
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: StreakView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Streak'), findsOneWidget);
        expect(find.text('Jaga apimu tetap menyala'), findsOneWidget);
        expect(find.text('1 HARI'), findsOneWidget);
        expect(find.text('Aman hari ini'), findsOneWidget);
        expect(find.text('Streak Aktif!'), findsOneWidget);
        expect(find.text('Rekor 2 hari'), findsOneWidget);

        expect(find.text('Minggu Ini'), findsOneWidget);
        expect(find.text('1 dari 7 hari'), findsOneWidget);
        expect(find.text('Target Streak'), findsOneWidget);
        expect(find.text('Hari 1 dari 7'), findsOneWidget);
        expect(find.text('Aktif'), findsOneWidget);
        expect(find.text('Terkunci'), findsNWidgets(2));

        expect(find.text('Pelindung Streak'), findsOneWidget);
        expect(find.text('0/3 tersimpan'), findsOneWidget);
        expect(find.text('1 Hari aktif bulan ini'), findsOneWidget);
        expect(find.text('0 Pelindung dipakai'), findsOneWidget);
        expect(find.text('Kosong'), findsNWidgets(3));
        expect(find.text('Belum ada pelindung tersimpan'), findsOneWidget);
        expect(find.text('Cara kerja pelindung'), findsOneWidget);

        expect(find.text('Desember 2026'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('streak-calendar-target-flag')),
          findsOneWidget,
        );
        expect(find.text('Selesaikan Misi Harian'), findsOneWidget);
        expect(find.text('Cari destinasi terdekat'), findsOneWidget);
        expect(find.byKey(const ValueKey('streak-share-button')), findsNothing);
        expect(find.byIcon(Icons.share_rounded), findsNothing);
        expect(find.byType(AnimatedStreakFlame), findsOneWidget);
        expect(
          tester
              .widget<AnimatedStreakFlame>(find.byType(AnimatedStreakFlame))
              .isActive,
          isTrue,
        );

        // Month navigation works.
        await tester.tap(find.byKey(const ValueKey('streak-calendar-next')));
        await tester.pumpAndSettle();
        expect(find.text('Januari 2027'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('streak-calendar-prev')));
        await tester.pumpAndSettle();
        expect(find.text('Desember 2026'), findsOneWidget);

        // Shield info sheet opens from both triggers.
        await tester.tap(find.byKey(const ValueKey('streak-shield-info')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('streak-shield-sheet')), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('streak-shield-sheet-close')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('streak-stat-shields')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('streak-shield-sheet')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('renders inactive protected S2 state with countdown', (
      tester,
    ) async {
      useViewport(tester, const Size(390, 2800));
      final container = ProviderContainer(
        overrides: [
          streakClockProvider.overrideWithValue(() => fixedNow),
          streakRepositoryProvider.overrideWithValue(
            ServerStreakRepository(_inactiveProtectedStreakData()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: StreakView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('5 HARI'), findsOneWidget);
      expect(find.text('Perlu dijaga'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('streak-countdown-pill')),
        findsOneWidget,
      );
      expect(find.text('2/3 tersimpan'), findsOneWidget);
      expect(find.text('Streak-mu terlindungi besok'), findsOneWidget);
    });

    testWidgets('scrolls S2 on 360x740 without overflow', (tester) async {
      useViewport(tester, const Size(360, 740));
      final container = ProviderContainer(
        overrides: [
          streakClockProvider.overrideWithValue(() => fixedNow),
          streakRepositoryProvider.overrideWithValue(
            ServerStreakRepository(_activeStreakData()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: StreakView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Desember 2026'), findsOneWidget);
    });

    testWidgets('renders 0-day extinguished streak flame with gray accents cleanly', (
      tester,
    ) async {
      useViewport(tester, const Size(390, 2800));
      final zeroData = StreakData(
        currentStreak: 0,
        recordStreak: 0,
        activeSince: fixedNow,
        lastActiveDate: fixedNow,
        activeDays: const <DateTime>{},
        milestones: const [],
        shieldsUsed: 0,
        shieldsOwned: 0,
        shieldCapacity: 3,
        shieldEarnEveryDays: 7,
        dailyXpReward: 50,
      );
      final container = ProviderContainer(
        overrides: [
          streakClockProvider.overrideWithValue(() => fixedNow),
          streakRepositoryProvider.overrideWithValue(
            ServerStreakRepository(zeroData),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: StreakView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('streak-share-button')), findsNothing);
      expect(find.byIcon(Icons.share_rounded), findsNothing);
      expect(find.byType(AnimatedStreakFlame), findsOneWidget);
      expect(
        tester
            .widget<AnimatedStreakFlame>(find.byType(AnimatedStreakFlame))
            .isActive,
        isFalse,
      );
      expect(find.text('0 HARI'), findsOneWidget);
      expect(find.text('Belum mulai'), findsOneWidget);
      expect(find.text('Mulai Streak!'), findsOneWidget);
      expect(find.text('0 dari 7 hari'), findsOneWidget);
    });
  });

  group('Bottom bar tidak menutupi isi layar', () {
    final screens = <String, (Widget, String)>{
      'Jarak Tempuh': (const JourneyView(), 'journey-explore-button'),
      'Streak': (const StreakView(), 'streak-find-destination-button'),
    };
    for (final MapEntry(key: name, value: (screen, buttonKey))
        in screens.entries) {
      testWidgets('$name tetap menampilkan isi di layar ponsel', (
        tester,
      ) async {
        useViewport(tester, const Size(412, 915));
        await tester.pumpWidget(
          ProviderScope(child: MaterialApp(home: screen)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(tester.getSize(find.byType(ListView)).height, greaterThan(500));
        expect(
          tester.getTopLeft(find.byKey(ValueKey(buttonKey))).dy,
          greaterThan(700),
        );
      });
    }
  });

  group('Card Streak jarak tempuh (HubWeeklyStatCards)', () {
    for (final width in [360.0, 430.0]) {
      testWidgets(
        'renders twin cards without overflow and handles taps at ${width.toInt()}px',
        (tester) async {
          useViewport(tester, Size(width, 900));
          final now = DateTime(2026, 12, 2, 10, 0);
          final journeyState = _populatedJourneyState();
          final streakState = StreakState(
            data: _activeStreakData(),
            now: now,
            visibleMonth: DateTime(2026, 12),
          );
          var journeyTapped = 0;
          var streakTapped = 0;

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: HubWeeklyStatCards(
                  journey: journeyState,
                  streak: streakState,
                  onJourneyTap: () => journeyTapped++,
                  onStreakTap: () => streakTapped++,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Jarak Tempuh'), findsOneWidget);
          expect(find.text('3.491 km'), findsOneWidget);
          expect(find.text('+66,8 km · 7 hari'), findsOneWidget);
          expect(find.text('Streak'), findsOneWidget);
          expect(find.text('1 hari'), findsOneWidget);
          expect(find.text('Rekor 2 hari'), findsOneWidget);

          await tester.tap(find.byKey(const ValueKey('hub-journey-card')));
          await tester.tap(find.byKey(const ValueKey('hub-streak-card')));
          expect(journeyTapped, 1);
          expect(streakTapped, 1);
        },
      );
    }
  });
}
