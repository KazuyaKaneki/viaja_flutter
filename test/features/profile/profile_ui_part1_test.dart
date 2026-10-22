import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/views/change_password_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/views/gallery_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_gallery_preview.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_selection_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_upload_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';

void main() {
  group('Profile UI Widget Tests', () {
    testWidgets(
      'renders ProfileMainView with all sections on 360dp without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: ProfileMainView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Profil'), findsOneWidget);
        expect(find.text('ArkansasPP'), findsOneWidget);
        expect(find.text('@arkangaming123'), findsOneWidget);
        expect(find.text('Level 14 Wanderer'), findsOneWidget);
        expect(find.text('Penjelajah Sejati'), findsNothing);
        expect(
          find.byKey(const ValueKey('profile-explorer-id-card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('profile-travel-odometer')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Lencana Terpilih'), findsOneWidget);
        expect(find.text('Galeri Foto Petualangan'), findsOneWidget);
        expect(find.text('AKUN'), findsOneWidget);
        expect(find.text('Edit Profile'), findsOneWidget);
        expect(find.text('Ubah Password'), findsOneWidget);
        expect(find.text('Keluar dari Akun'), findsOneWidget);
      },
    );

    testWidgets('renders ProfileEditView with form fields and updates state', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: ProfileEditView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Nama Lengkap'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Tersedia'), findsOneWidget);
      expect(find.text('Simpan Perubahan'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
    });

    testWidgets('renders ChangePasswordView and validates password strength', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: ChangePasswordView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ubah Password'), findsOneWidget);
      expect(find.text('Amankan Akun Anda'), findsOneWidget);
      expect(find.text('Kata Sandi Saat Ini'), findsOneWidget);
      expect(find.text('Kata Sandi Baru'), findsOneWidget);
      expect(find.text('Lemah'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Masukkan kata sandi baru'),
        'StrongP@ssw0rd!',
      );
      await tester.pumpAndSettle();

      expect(find.text('Kuat'), findsOneWidget);
    });

    testWidgets(
      'renders BadgesListView with categories and opens BadgeDetailSheet',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: BadgesListView())),
        );
        await tester.pumpAndSettle();

        expect(find.text('Badge'), findsOneWidget);
        expect(find.text('Koleksi Lencana'), findsOneWidget);
        expect(find.text('Koleksi Terbuka'), findsNothing);
        expect(find.text('Borobudur'), findsWidgets);

        await tester.tap(find.text('Borobudur').first);
        await tester.pumpAndSettle();

        expect(find.text('Borobudur Master Kuil'), findsOneWidget);
        expect(find.text('+1200 XP Diklaim'), findsOneWidget);
      },
    );

    testWidgets('renders GalleryView and switches layout mode', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: GalleryView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Galeri Foto'), findsOneWidget);
      expect(find.text('Foto Unggah'), findsOneWidget);
      expect(find.text('+ Unggah'), findsOneWidget);
      expect(find.text('Borobudur Sunrise'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.view_agenda_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Semua Cerita Tertangkap Sempurna'), findsOneWidget);
    });

    testWidgets('renders FollowersView with search and tab switching', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: FollowersView())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mengikuti'), findsWidgets);
      expect(find.text('1.8k Pengikut'), findsOneWidget);
      expect(find.text('420 Mengikuti'), findsOneWidget);

      await tester.tap(find.text('1.8k Pengikut'));
      await tester.pumpAndSettle();

      expect(find.text('Pengikut'), findsWidgets);
    });

    testWidgets('opens PhotoUploadSheet and displays upload slots', (
      tester,
    ) async {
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

      expect(find.text('Tambah Foto Galeri'), findsOneWidget);
      expect(find.text('Ambil Kamera'), findsOneWidget);
      expect(find.text('Pilih dari Galeri'), findsOneWidget);
      expect(find.text('FOTO TERPILIH'), findsOneWidget);
      expect(find.text('Unggah Foto'), findsOneWidget);
    });

    testWidgets('displays ProfileDialogs confirm logout dialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    ProfileDialogs.showConfirmLogout(context: context),
                child: const Text('Logout'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Keluar dari Akun?'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
    });

    testWidgets(
      'MainNavigationScaffold navigates to ProfileMainView when tapping profile nav item',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: MainNavigationScaffold()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.person_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('Profil'), findsOneWidget);
        expect(find.text('ArkansasPP'), findsOneWidget);
        expect(find.byIcon(Icons.person_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'ContributorMyEventsView button has single plus icon and exact label',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorMyEventsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Buat Event & Ekspedisi Baru'), findsOneWidget);
        expect(find.text('+ Buat Event & Ekspedisi Baru'), findsNothing);
        expect(find.byIcon(Icons.add_circle_outline_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'ContributorDestinationFormView navigation buttons have centered arrow icons',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(find.text('Kembali'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
        expect(find.text('Lanjut: Titik Koordinat GPS'), findsOneWidget);
      },
    );

    testWidgets(
      'ContributorDestinationFormView photo spots support add and delete',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('2 foto'), findsOneWidget);
        expect(find.text('Sampul Utama'), findsOneWidget);
        expect(find.text('Pos 1 Lembah'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
        await tester.pumpAndSettle();

        expect(find.text('1 foto'), findsOneWidget);

        await tester.tap(find.text('+ Foto Spot'));
        await tester.pumpAndSettle();

        expect(find.text('Tambah Foto Spot Rute'), findsOneWidget);
        await tester.tap(find.text('Tambahkan Foto Spot'));
        await tester.pumpAndSettle();

        expect(find.text('2 foto'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileGalleryPreview filters photos reactively on category chip tap',
      (tester) async {
        String selected = 'Semua Foto (2)';
        final photos = [
          const ProfilePhoto(
            id: 'p1',
            title: 'Candi',
            location: 'Magelang',
            date: '2026',
            likesCount: 10,
            imagePath: 'assets/images/destination_borobudur.png',
            categoryTag: 'Wisata Budaya',
          ),
          const ProfilePhoto(
            id: 'p2',
            title: 'Gunung',
            location: 'Dieng',
            date: '2026',
            likesCount: 20,
            imagePath: 'assets/images/search/kawah_ijen_hd.jpg',
            categoryTag: 'Gunung & Alam',
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (ctx, setLocal) {
                  return ProfileGalleryPreview(
                    photos: photos,
                    selectedFilter: selected,
                    onFilterSelected: (newFilter) {
                      setLocal(() => selected = newFilter);
                    },
                    onViewAllTap: () {},
                    onUploadTap: () {},
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Semua Foto (2)'), findsOneWidget);
        expect(find.text('Gunung & Alam'), findsOneWidget);

        await tester.tap(find.text('Gunung & Alam'));
        await tester.pumpAndSettle();

        expect(selected, 'Gunung & Alam');
      },
    );

    testWidgets(
      'ContributorMyEventsView button has single plus icon and exact label',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorMyEventsView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Buat Event & Ekspedisi Baru'), findsOneWidget);
        expect(find.text('+ Buat Event & Ekspedisi Baru'), findsNothing);
        expect(find.byIcon(Icons.add_circle_outline_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'ContributorDestinationFormView navigation buttons have centered arrow icons',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
        expect(find.text('Kembali'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
        expect(find.text('Lanjut: Titik Koordinat GPS'), findsOneWidget);
      },
    );

    testWidgets(
      'ContributorDestinationFormView photo spots support add and delete',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorDestinationFormView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('2 foto'), findsOneWidget);
        expect(find.text('Sampul Utama'), findsOneWidget);
        expect(find.text('Pos 1 Lembah'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
        await tester.pumpAndSettle();

        expect(find.text('1 foto'), findsOneWidget);

        await tester.tap(find.text('+ Foto Spot'));
        await tester.pumpAndSettle();

        expect(find.text('Tambah Foto Spot Rute'), findsOneWidget);
        await tester.tap(find.text('Tambahkan Foto Spot'));
        await tester.pumpAndSettle();

        expect(find.text('2 foto'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileGalleryPreview filters photos reactively on category chip tap',
      (tester) async {
        String selected = 'Semua Foto (2)';
        final photos = [
          const ProfilePhoto(
            id: 'p1',
            title: 'Candi',
            location: 'Magelang',
            date: '2026',
            likesCount: 10,
            imagePath: 'assets/images/destination_borobudur.png',
            categoryTag: 'Wisata Budaya',
          ),
          const ProfilePhoto(
            id: 'p2',
            title: 'Gunung',
            location: 'Dieng',
            date: '2026',
            likesCount: 20,
            imagePath: 'assets/images/search/kawah_ijen_hd.jpg',
            categoryTag: 'Gunung & Alam',
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (ctx, setLocal) {
                  return ProfileGalleryPreview(
                    photos: photos,
                    selectedFilter: selected,
                    onFilterSelected: (newFilter) {
                      setLocal(() => selected = newFilter);
                    },
                    onViewAllTap: () {},
                    onUploadTap: () {},
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Semua Foto (2)'), findsOneWidget);
        expect(find.text('Gunung & Alam'), findsOneWidget);

        await tester.tap(find.text('Gunung & Alam'));
        await tester.pumpAndSettle();

        expect(selected, 'Gunung & Alam');
      },
    );

    testWidgets('BadgeSelectionSheet allows selecting up to 4 badges', (
      tester,
    ) async {
      final badges = [
        const ProfileBadge(
          id: 'b1',
          name: 'Badge 1',
          subtitle: 'Sub 1',
          location: 'Loc 1',
          description: 'Desc 1',
          category: BadgeCategory.rareAndEvent,
          xpReward: 100,
          isUnlocked: true,
          difficulty: BadgeDifficulty.easy,
        ),
        const ProfileBadge(
          id: 'b2',
          name: 'Badge 2',
          subtitle: 'Sub 2',
          location: 'Loc 2',
          description: 'Desc 2',
          category: BadgeCategory.unesco,
          xpReward: 200,
          isUnlocked: true,
          difficulty: BadgeDifficulty.medium,
        ),
      ];

      List<String> saved = [];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BadgeSelectionSheet(
              allBadges: badges,
              initialSelectedIds: const ['b1'],
              onSave: (ids) => saved = ids,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pilih Lencana Terpilih'), findsOneWidget);
      expect(find.text('1/4 Terpilih'), findsOneWidget);

      await tester.tap(find.text('Badge 2 • Sub 2'));
      await tester.pumpAndSettle();

      expect(find.text('2/4 Terpilih'), findsOneWidget);

      await tester.tap(find.text('Simpan Lencana Terpilih'));
      await tester.pumpAndSettle();

      expect(saved, ['b1', 'b2']);
    });
  });
}
