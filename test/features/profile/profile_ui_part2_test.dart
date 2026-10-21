import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/views/gallery_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_destinations_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_creator_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_upload_sheet.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_detail_sheet.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_feed_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_header_widget.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_back_button.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_route_map_widget.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

void main() {
  group('Profile UI Widget Tests', () {
    testWidgets(
      'PhotoDetailSheet renders Unggah ke Feeds and opens FeedCreatePostView',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const photo = ProfilePhoto(
          id: 'photo-1',
          title: 'Borobudur Sunrise',
          location: 'Borobudur, Magelang',
          date: '14 Okt 2026',
          likesCount: 248,
          imagePath: 'assets/images/destination_borobudur.png',
          categoryTag: 'Wisata Budaya',
          caption: 'Pemandangan magis Candi Borobudur saat kabut fajar.',
        );

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(body: PhotoDetailSheet(photo: photo)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Unggah ke Feeds'), findsOneWidget);
        expect(find.text('Tutup Tampilan'), findsOneWidget);
        expect(find.byIcon(Icons.share_outlined), findsNothing);

        await tester.tap(find.text('Unggah ke Feeds'));
        await tester.pumpAndSettle();

        expect(find.byType(FeedCreatePostView), findsOneWidget);
        expect(find.text('Quest: Eksplorasi Candi Borobudur'), findsOneWidget);
        expect(find.text('Misi Selesai: Candi Borobudur'), findsOneWidget);
      },
    );

    testWidgets(
      'BadgeDetailSheet renders distinct cyan gradient for Suhu Dingin badge',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const badge = ProfileBadge(
          id: 'suhu-dingin-puncak-es',
          name: 'Suhu Dingin',
          subtitle: 'Puncak Es',
          location: 'Kawah Ijen, Banyuwangi • Jawa Timur',
          description: 'Pencapaian ketahanan fisik di medan bersuhu ekstrem.',
          category: BadgeCategory.rareAndEvent,
          xpReward: 350,
          isUnlocked: true,
          iconKey: 'ice',
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: BadgeDetailSheet(badge: badge)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Suhu Dingin Puncak Es'), findsOneWidget);
        expect(find.byIcon(Icons.ac_unit_rounded), findsOneWidget);

        final containerFinder = find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).gradient is LinearGradient &&
              ((w.decoration as BoxDecoration).gradient as LinearGradient)
                  .colors
                  .contains(AppColors.infoCyan),
        );
        expect(containerFinder, findsOneWidget);
      },
    );

    testWidgets(
      'ProfileFeedSection opens liked posts and saved posts sheets on interactive tap',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(child: ProfileFeedSection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Riwayat Suka'), findsOneWidget);
        expect(find.text('Riwayat Simpan'), findsOneWidget);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ProfileFeedSection)),
        );
        container
            .read(feedsViewModelProvider.notifier)
            .toggleLike('pantai-pink-rakhuy');
        container
            .read(feedsViewModelProvider.notifier)
            .toggleSave('danau-toba-bahrul');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Riwayat Suka'));
        await tester.pumpAndSettle();

        expect(
          find.text('Daftar cerita petualangan yang kamu beri tanda suka'),
          findsOneWidget,
        );
        expect(find.text('Rakhuy Explorer'), findsOneWidget);
        expect(find.text('@rakhawav'), findsOneWidget);

        await tester.tap(find.byType(ProfileBackButton));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Riwayat Simpan'));
        await tester.pumpAndSettle();

        expect(
          find.text('Daftar postingan petualangan yang kamu simpan'),
          findsOneWidget,
        );
        expect(find.text('Bahrul Explorer'), findsOneWidget);
        expect(find.text('@bahrululum'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileEditView renders camera buttons for changing avatar and cover',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: ProfileEditView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Edit Profil'), findsOneWidget);
        expect(find.byIcon(Icons.camera_alt_rounded), findsNWidgets(2));
      },
    );

    testWidgets(
      'ProfileMainView opens ProfileLevelDetailSheet when level chip is tapped',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ProfileMainView(isContributor: false)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Level 14 Wanderer'), findsOneWidget);
        await tester.tap(find.text('Level 14 Wanderer'));
        await tester.pumpAndSettle();

        expect(find.text('Rincian Level & Progres XP'), findsOneWidget);
        expect(find.text('Cara Memperoleh XP'), findsOneWidget);
        expect(find.text('Check-in Waypoint & Spot'), findsOneWidget);
        expect(find.text('Selesaikan Misi & Ekspedisi'), findsOneWidget);
        expect(find.textContaining('Keuntungan Level'), findsNothing);
        expect(find.text('Mengerti'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileMainView opens ProfileShareSheet when share button is tapped',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ProfileMainView(isContributor: false)),
          ),
        );
        await tester.pumpAndSettle();

        final shareButton = find.byTooltip('Bagikan Profil');
        expect(shareButton, findsOneWidget);

        await tester.tap(shareButton);
        await tester.pumpAndSettle();

        expect(find.text('Bagikan Profil Penjelajah'), findsOneWidget);
        expect(find.text('VIAJA PASSPORT'), findsOneWidget);
        expect(find.text('VERIFIED'), findsOneWidget);
        expect(find.text('Salin Tautan Profil'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileHeaderWidget renders level chip and does not render title chip',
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
          rankTitle: 'Penjelajah Sejati',
          destinationsCount: 42,
          followersCount: 1800,
          followingCount: 420,
          photosCount: 20,
          xp: 14250,
          avatarPath: 'assets/images/profiluser.png',
          coverPath: 'assets/images/backgrounduser.png',
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: ProfileHeaderWidget(profile: profile)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Level 14 Wanderer'), findsOneWidget);
        expect(find.text('Penjelajah Sejati'), findsNothing);

        final levelChipFinder = find.ancestor(
          of: find.text('Level 14 Wanderer'),
          matching: find.byType(Container),
        );

        final levelSize = tester.getSize(levelChipFinder.first);
        expect(levelSize.height, equals(26.0));
        expect(levelSize.width, lessThan(250.0));
      },
    );

    testWidgets('ProfileFeedSection cards do not render chevron icons', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: ProfileFeedSection())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Suka'), findsOneWidget);
      expect(find.text('Riwayat Simpan'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets(
      'PhotoUploadSheet source cards have equal height and render action options',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => PhotoUploadSheet.show(context),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final cameraFinder = find.ancestor(
          of: find.text('Ambil Kamera'),
          matching: find.byType(Container),
        );
        final galleryFinder = find.ancestor(
          of: find.text('Pilih dari Galeri'),
          matching: find.byType(Container),
        );

        final cameraSize = tester.getSize(cameraFinder.first);
        final gallerySize = tester.getSize(galleryFinder.first);
        expect(cameraSize.height, equals(gallerySize.height));
        expect(cameraSize.height, equals(106.0));
      },
    );

    testWidgets(
      'GalleryView renders without errors when user has custom avatar path',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: GalleryView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Galeri Foto'), findsOneWidget);
        expect(find.text('Foto Unggah'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ProfileBackButton renders squircle cardWhite with brandBlue chevron icon',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: Scaffold(body: ProfileBackButton())),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ProfileBackButton), findsOneWidget);
        expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
        final icon = tester.widget<Icon>(
          find.byIcon(Icons.chevron_left_rounded),
        );
        expect(icon.color, equals(AppColors.brandBlue));
        expect(icon.size, equals(26.0));

        final material = tester.widget<Material>(
          find.descendant(
            of: find.byType(ProfileBackButton),
            matching: find.byType(Material),
          ),
        );
        expect(material.color, equals(AppColors.cardWhite));
        expect(material.borderRadius, equals(BorderRadius.circular(10)));
      },
    );

    testWidgets(
      'ContributorMyDestinationsView renders current user profile dynamically',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorMyDestinationsView()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('ArkansasPP'), findsOneWidget);
        expect(find.text('@arkangaming123 • Kontributor'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ContributorEventFormView has cover banner upload button', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: ContributorEventFormView()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Foto Cover Banner *'), findsOneWidget);
      expect(find.text('Unggah Foto Cover (Maks 5MB)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ContributorRouteMapWidget renders with controls and stats', (
      tester,
    ) async {
      const testPois = [
        ContributorPoi(
          id: 'p1',
          name: 'Pos 1',
          type: 'Pos Perizinan',
          elevationMdpl: 601,
          lat: -8.3612,
          lng: 116.4091,
          isPrimary: true,
        ),
        ContributorPoi(
          id: 'p2',
          name: 'Puncak',
          type: 'Puncak',
          elevationMdpl: 3726,
          lat: -8.4114,
          lng: 116.4572,
          isPrimary: false,
        ),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ContributorRouteMapWidget(pois: testPois, height: 300),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Satelit'), findsOneWidget);
      expect(find.text('Mode Draw Off'), findsOneWidget);
      expect(find.text('ELEVASI PEAK'), findsOneWidget);
      expect(find.text('3,726 mdpl'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'ContributorEventFormView renders dynamic destinations and grand prize settings',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorEventFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DESTINASI EVENT'), findsOneWidget);
        expect(find.text('3 Destinasi'), findsOneWidget);
        expect(find.text('+ Tambah Destinasi Event'), findsOneWidget);
        expect(
          find.text('Lengkapi Detail Perjalanan & Publikasikan'),
          findsNothing,
        );
        expect(find.text('Kategori Event *'), findsNothing);
        expect(find.text('JADWAL & MEETING POINT'), findsNothing);
        expect(find.text('HADIAH & BONUS REWARD XP'), findsOneWidget);
        expect(find.text('KETENTUAN & REGULASI EVENT'), findsOneWidget);
        expect(find.text('Nama Hadiah Utama (Grand Prize) *'), findsOneWidget);
        expect(find.text('Jersey Real Madrid'), findsOneWidget);
        expect(find.text('+500 XP'), findsOneWidget);

        await tester.tap(find.text('+ Tambah Destinasi Event'));
        await tester.pumpAndSettle();

        expect(find.text('Pilih Destinasi untuk Pos Baru'), findsOneWidget);
        await tester.tap(find.text('Gunung Prau'));
        await tester.pumpAndSettle();

        expect(find.text('4 Destinasi'), findsOneWidget);
        expect(find.text('Pos 04'), findsOneWidget);

        final deleteButtons = find.byIcon(Icons.delete_outline_rounded);
        expect(deleteButtons, findsWidgets);
        await tester.tap(deleteButtons.last);
        await tester.pumpAndSettle();

        expect(find.text('3 Destinasi'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('ContributorCreatorSection renders + Misi button', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ContributorCreatorSection(
              onAddDestination: () {},
              onCreateEvent: () {},
              onCreateMission: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+ Misi'), findsOneWidget);
      expect(find.byIcon(Icons.flag_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
