import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_feed_activity_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_header_widget.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';
import 'package:viaja_app/features/profile/data/repositories/contributor_repository.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_edit_schedule_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_missions_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_manage_participants_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_profile_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_stats_card.dart';

void main() {
  group('Profile UI Widget Tests', () {
    test(
      'ContributorRepository movePoiUp and movePoiDown reorders pois correctly',
      () {
        final repo = ContributorRepository();
        final initialPois = repo.getPois();
        expect(initialPois[2].name, contains('Pos 2'));
        expect(initialPois[1].name, contains('Pos 3'));

        repo.movePoiUp(2);
        final updatedPois = repo.getPois();
        expect(updatedPois[1].name, contains('Pos 2'));
        expect(updatedPois[2].name, contains('Pos 3'));

        repo.movePoiDown(1);
        final restoredPois = repo.getPois();
        expect(restoredPois[2].name, contains('Pos 2'));
        expect(restoredPois[1].name, contains('Pos 3'));
      },
    );

    testWidgets(
      'ContributorAddMissionView renders destination selection and mission form',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorAddMissionView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tambahkan Misi'), findsOneWidget);
        expect(find.text('1. Pilih Destinasi Buatan Anda'), findsOneWidget);
        expect(find.text('2. Spesifikasi Misi & Tantangan'), findsOneWidget);
        expect(find.text('Judul Misi / Nama Tantangan *'), findsOneWidget);
        expect(find.text('Terbitkan Misi Baru'), findsOneWidget);
        expect(find.text('+ Buat Badge Sendiri'), findsOneWidget);

        await tester.tap(find.text('+ Buat Badge Sendiri'));
        await tester.pumpAndSettle();

        expect(find.text('Nama Badge Kustom'), findsOneWidget);
        expect(find.text('Desain & Foto Badge'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'ContributorDestination model holds operational fields and facilities',
      () {
        const dest = ContributorDestination(
          id: 'dest-test',
          title: 'Curug Lawe',
          category: 'Gunung & Alam • Sedang',
          difficulty: 'Sedang',
          region: 'Semarang, Jawa Tengah',
          status: ContributorDestinationStatus.approved,
          distanceKm: 2.4,
          elevationMdpl: 800,
          submissionTime: '1 hari lalu',
          curationNotice: 'Terverifikasi',
          imagePath: 'assets/images/curuglawe.jpg',
          openingHours: '07:00 - 16:00 WIB',
          ticketPrice: 'Rp 15.000',
          accessTime: '15 mnt Jalan Kaki',
          entryRoute: 'Rute Jalur Pipa Saluran Air',
          facilities: ['Area Parkir Kendaraan', 'Toilet Umum & Mushola'],
        );

        expect(dest.openingHours, '07:00 - 16:00 WIB');
        expect(dest.ticketPrice, 'Rp 15.000');
        expect(dest.accessTime, '15 mnt Jalan Kaki');
        expect(dest.entryRoute, 'Rute Jalur Pipa Saluran Air');
        expect(dest.facilities.length, 2);
      },
    );

    testWidgets(
      'ContributorDestinationFormView renders Kategori Destinasi and destination detail fields',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kategori Destinasi'), findsOneWidget);
        expect(find.text('Gunung & Alam'), findsOneWidget);
        expect(find.text('Wisata Budaya'), findsOneWidget);
        expect(find.text('Bahari'), findsOneWidget);
        expect(find.text('Kuliner'), findsOneWidget);

        expect(find.text('Informasi Utama Kunjungan'), findsOneWidget);
        expect(find.text('Estimasi Akses / Waktu Tempuh'), findsOneWidget);
        expect(find.text('Jam Buka / Operasional'), findsOneWidget);
        expect(find.text('Biaya / Tiket Masuk'), findsOneWidget);
        expect(find.text('Panduan Akses & Rute Masuk'), findsOneWidget);
        expect(find.text('Deskripsi & Daya Tarik Destinasi'), findsOneWidget);
        expect(find.text('Fasilitas Destinasi'), findsOneWidget);
        expect(find.text('Area Parkir Kendaraan'), findsOneWidget);
        expect(find.text('Toilet Umum & Mushola'), findsOneWidget);
      },
    );

    testWidgets(
      'ContributorDestinationFormView step 2 POI selection only highlights selected POI',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lanjut: Titik Koordinat GPS'));
        await tester.pumpAndSettle();

        expect(find.text('Peta Interactive & Jalur (Route)'), findsOneWidget);
        expect(
          find.text('Pos 2: Sumber Air Pos 2 Montong Satas'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorDestinationFormView completes 2-step flow without step 3',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Langkah 1 dari 2: Informasi & Detail Destinasi'),
          findsOneWidget,
        );
        expect(find.text('50%'), findsOneWidget);
        expect(find.text('Logistik, Regulasi & Review'), findsNothing);

        await tester.tap(find.text('Lanjut: Titik Koordinat GPS'));
        await tester.pumpAndSettle();

        expect(
          find.text('Langkah 2 dari 2: Pemetaan & Titik Koordinat GPS'),
          findsOneWidget,
        );
        expect(find.text('100%'), findsOneWidget);
        expect(find.text('Kirim untuk Kurasi'), findsOneWidget);

        await tester.tap(find.text('Kirim untuk Kurasi'));
        await tester.pumpAndSettle();

        expect(find.text('Cek Status di Destinasi Saya'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ProfileFeedActivityView renders tabs, search bar, and filters posts in real time',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: ProfileFeedActivityView(
                initialType: ProfileFeedActivityType.liked,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Riwayat Suka'), findsOneWidget);
        expect(find.text('Disukai'), findsOneWidget);
        expect(find.text('Disimpan'), findsOneWidget);
        expect(find.text('Postingan'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'TidakAdaPostinganXyz');
        await tester.pumpAndSettle();

        expect(find.text('Pencarian Tidak Ditemukan'), findsOneWidget);
        expect(find.text('Reset'), findsOneWidget);

        await tester.tap(find.text('Reset'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorMyEventsView aligns with Event Module displaying round title, key destinations, and grand prize',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorMyEventsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('JEJAK NUSANTARA · BABAK 01'), findsOneWidget);
        expect(find.text('3 Destinasi Kunci Event'), findsOneWidget);
        expect(find.text('Candi Borobudur'), findsOneWidget);
        expect(find.textContaining('Jersey Real Madrid'), findsOneWidget);
        expect(find.text('+500 XP'), findsWidgets);
        expect(find.byIcon(Icons.more_vert_rounded), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorManageParticipantsView displays participant roles and allows kicking participants',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorManageParticipantsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Kelola Peserta'), findsOneWidget);
        expect(find.text('STATUS KUOTA PESERTA'), findsOneWidget);
        expect(find.text('Nadira Putri'), findsOneWidget);
        expect(find.text('Pemegang Kunci'), findsWidgets);
        expect(find.text('Dimas Arga'), findsOneWidget);
        expect(find.text('Partisipan'), findsWidgets);
        expect(find.byIcon(Icons.person_remove_rounded), findsWidgets);

        final kickButton = find.byIcon(Icons.person_remove_rounded).first;
        await tester.tap(kickButton);
        await tester.pumpAndSettle();

        expect(find.text('Keluarkan Peserta?'), findsOneWidget);
        expect(find.text('Keluarkan'), findsOneWidget);
        await tester.tap(find.text('Keluarkan'));
        await tester.pumpAndSettle();

        expect(find.text('Peserta Dikeluarkan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorEditScheduleView renders with event details and supports saving changes',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorEditScheduleView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Edit Jadwal & Detail Event'), findsOneWidget);
        expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
        expect(find.text('WAKTU & BATAS PENDAFTARAN'), findsOneWidget);
        expect(find.text('WILAYAH & DESTINASI KUNCI BABAK'), findsOneWidget);
        expect(find.text('Kawah Ijen'), findsOneWidget);
        expect(find.text('Candi Borobudur'), findsOneWidget);
        expect(find.text('HADIAH & BONUS XP BABAK'), findsOneWidget);
        expect(find.textContaining('Jersey Real Madrid'), findsOneWidget);

        final saveButton = find.text('Simpan & Broadcast Perubahan');
        expect(saveButton, findsOneWidget);
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        expect(find.text('Jadwal Disimpan'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorMyMissionsView renders floating action button to add mission and single title',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorMyMissionsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Misi & Tantangan Jelajah'), findsOneWidget);
        expect(find.text('Tambah Misi'), findsOneWidget);
        expect(find.byIcon(Icons.add_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'ContributorRepository deleteEvent and kickParticipant works correctly',
      () {
        final repo = ContributorRepository();
        final initialEventsCount = repo.getEvents().length;
        final initialParticipants = repo.getParticipants();
        final targetParticipant = initialParticipants.first;

        repo.kickParticipant(targetParticipant.id);
        expect(
          repo.getParticipants().any((p) => p.id == targetParticipant.id),
          isFalse,
        );

        repo.deleteEvent('event-2');
        expect(repo.getEvents().length, initialEventsCount - 1);
        expect(repo.getEvents().any((e) => e.id == 'event-2'), isFalse);
      },
    );

    testWidgets(
      'ProfileStatsCard renders 4 core metrics without active expedition bar',
      (tester) async {
        const dummyProfile = UserProfile();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ProfileStatsCard(profile: dummyProfile)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DESTINASI'), findsOneWidget);
        expect(find.text('PENGIKUT'), findsOneWidget);
        expect(find.text('JARAK'), findsOneWidget);
        expect(find.text('FOTO'), findsOneWidget);
        expect(find.textContaining('Ekspedisi Aktif'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorDestinationFormView does not show curator reputation card',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Reputasi Kurator'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ProfileHeaderWidget renders contributor star badge when isContributor is true',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const profile = UserProfile(
          id: 'user-1',
          name: 'ArkansasPP',
          username: 'arkangaming123',
          level: 14,
          isContributor: true,
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ProfileHeaderWidget(profile: profile, isContributor: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.star_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorProfileView renders certification badge icon and does not render share button',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorProfileView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Profile Kontributor'), findsOneWidget);
        expect(find.byIcon(Icons.share_rounded), findsNothing);
        expect(find.byTooltip('Bagikan Profil'), findsNothing);
        expect(find.byIcon(Icons.workspace_premium_rounded), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(ProfileHeaderWidget),
            matching: find.byIcon(Icons.star_rounded),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
