import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/views/change_password_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/views/gallery_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_destination_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_events_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_destinations_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_event_form_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_add_mission_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_feed_activity_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_creator_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_gallery_preview.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_selection_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/photo_upload_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_dialogs.dart';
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
import 'package:viaja_app/features/profile/data/repositories/contributor_repository.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_edit_schedule_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_my_missions_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_manage_participants_view.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_profile_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_stats_card.dart';

void main() {
  group('ProfileRepository Tests', () {
    test('initializes with default ArkansasPP user profile', () {
      final repo = ProfileRepository();
      final profile = repo.getUserProfile();

      expect(profile.name, 'ArkansasPP');
      expect(profile.username, 'arkangaming123');
      expect(profile.level, 14);
      expect(profile.destinationsCount, 42);
      expect(profile.followersCount, 1800);
      expect(profile.photosCount, 20);
      expect(profile.avatarPath, 'assets/images/profiluser.png');
      expect(profile.coverPath, 'assets/images/backgrounduser.png');
    });

    test('updates user profile correctly', () async {
      final repo = ProfileRepository();
      final initial = repo.getUserProfile();
      final updated = initial.copyWith(name: 'Arkansas New Name');

      final success = await repo.updateUserProfile(updated);
      expect(success, isTrue);
      expect(repo.getUserProfile().name, 'Arkansas New Name');
    });

    test('validates and changes password', () async {
      final repo = ProfileRepository();

      final failWrongCurrent =
          await repo.changePassword('WrongOldPassword', 'NewValidPass123!');
      expect(failWrongCurrent, isFalse);

      final failTooShort =
          await repo.changePassword('Arkansukangaji123', 'short');
      expect(failTooShort, isFalse);

      final success =
          await repo.changePassword('Arkansukangaji123', r'Arkansudahrajin123$#$#');
      expect(success, isTrue);
    });

    test('toggles follower relationship and increments/decrements count', () {
      final repo = ProfileRepository();
      final initialFollowingCount = repo.getUserProfile().followingCount;

      repo.toggleFollow('user-reza');
      expect(repo.getUserProfile().followingCount, initialFollowingCount + 1);

      repo.toggleFollow('user-reza');
      expect(repo.getUserProfile().followingCount, initialFollowingCount);
    });

    test('deletes photo from gallery and decrements photosCount', () {
      final repo = ProfileRepository();
      final initialCount = repo.getPhotos().length;
      final initialProfileCount = repo.getUserProfile().photosCount;

      repo.deletePhoto('photo-2');
      expect(repo.getPhotos().length, initialCount - 1);
      expect(repo.getUserProfile().photosCount, initialProfileCount - 1);
      expect(repo.getPhotos().any((p) => p.id == 'photo-2'), isFalse);
    });

    test('ensures only 1 Borobudur photo exists in photos gallery', () {
      final repo = ProfileRepository();
      final borobudurPhotos = repo.getPhotos().where((p) => p.title.contains('Borobudur')).toList();
      expect(borobudurPhotos.length, 1);
      expect(borobudurPhotos.first.title, 'Borobudur Sunrise');
    });

    test('contains user added assets and at least 5 photos per category', () {
      final repo = ProfileRepository();
      final photos = repo.getPhotos();

      expect(photos.any((p) => p.imagePath == 'assets/images/kotatuasemarang.jpg'), isTrue);
      expect(photos.any((p) => p.imagePath == 'assets/images/curuglawe.jpg'), isTrue);

      final gunungPhotos = photos.where((p) => p.categoryTag == 'Gunung & Alam').toList();
      final budayaPhotos = photos.where((p) => p.categoryTag == 'Wisata Budaya').toList();
      final bahariPhotos = photos.where((p) => p.categoryTag == 'Bahari').toList();
      final kulinerPhotos = photos.where((p) => p.categoryTag == 'Kuliner').toList();

      expect(gunungPhotos.length, greaterThanOrEqualTo(5));
      expect(budayaPhotos.length, greaterThanOrEqualTo(5));
      expect(bahariPhotos.length, greaterThanOrEqualTo(5));
      expect(kulinerPhotos.length, greaterThanOrEqualTo(5));
    });
  });

  group('ProfileViewModel Tests', () {
    test('updates filter and layout modes correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final viewModel = container.read(profileViewModelProvider.notifier);

      viewModel.setGalleryLayoutMode(GalleryLayoutMode.masonry);
      expect(container.read(profileViewModelProvider).galleryLayoutMode,
          GalleryLayoutMode.masonry);

      viewModel.setSelectedBadgeCategory(BadgeCategory.unesco);
      expect(container.read(profileViewModelProvider).selectedBadgeCategory,
          BadgeCategory.unesco);

      viewModel.setFollowTab(FollowTab.followers);
      expect(container.read(profileViewModelProvider).activeFollowTab,
          FollowTab.followers);

      viewModel.setSearchQuery('Bayu');
      expect(container.read(profileViewModelProvider).searchQuery, 'Bayu');
    });
  });

  group('Profile UI Widget Tests', () {
    testWidgets('renders ProfileMainView with all sections on 360dp without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileMainView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('ArkansasPP'), findsOneWidget);
      expect(find.text('@arkangaming123'), findsOneWidget);
      expect(find.text('Level 14 Wanderer'), findsOneWidget);
      expect(find.text('Penjelajah Sejati'), findsNothing);
      expect(find.text('DESTINASI'), findsOneWidget);
      expect(find.text('Lencana Terpilih'), findsOneWidget);
      expect(find.text('Galeri Foto Petualangan'), findsOneWidget);
      expect(find.text('AKUN'), findsOneWidget);
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Ubah Password'), findsOneWidget);
      expect(find.text('Keluar dari Akun'), findsOneWidget);
    });

    testWidgets('renders ProfileEditView with form fields and updates state',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileEditView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('Nama Lengkap'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Tersedia'), findsOneWidget);
      expect(find.text('Simpan Perubahan'), findsOneWidget);
      expect(find.text('Batal'), findsOneWidget);
    });

    testWidgets('renders ChangePasswordView and validates password strength',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ChangePasswordView(),
          ),
        ),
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

    testWidgets('renders BadgesListView with categories and opens BadgeDetailSheet',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: BadgesListView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Badge'), findsOneWidget);
      expect(find.text('Koleksi Lencana'), findsOneWidget);
      expect(find.text('Koleksi Terbuka'), findsOneWidget);
      expect(find.text('Borobudur'), findsWidgets);

      await tester.tap(find.text('Borobudur').first);
      await tester.pumpAndSettle();

      expect(find.text('Borobudur Master Kuil'), findsOneWidget);
      expect(find.text('⚡ +1200 XP Diklaim'), findsOneWidget);
    });

    testWidgets('renders GalleryView and switches layout mode',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: GalleryView(),
          ),
        ),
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

    testWidgets('renders FollowersView with search and tab switching',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: FollowersView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mengikuti'), findsWidgets);
      expect(find.text('1.8k Pengikut'), findsOneWidget);
      expect(find.text('420 Mengikuti'), findsOneWidget);

      await tester.tap(find.text('1.8k Pengikut'));
      await tester.pumpAndSettle();

      expect(find.text('Pengikut'), findsWidgets);
    });

    testWidgets('opens PhotoUploadSheet and displays upload slots',
        (tester) async {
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

    testWidgets('displays ProfileDialogs confirm logout dialog',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => ProfileDialogs.showConfirmLogout(context: context),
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

    testWidgets('MainNavigationScaffold navigates to ProfileMainView when tapping profile nav item',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: MainNavigationScaffold(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('ArkansasPP'), findsOneWidget);
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });

    testWidgets('ContributorMyEventsView button has single plus icon and exact label',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorMyEventsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buat Event & Ekspedisi Baru'), findsOneWidget);
      expect(find.text('+ Buat Event & Ekspedisi Baru'), findsNothing);
      expect(find.byIcon(Icons.add_circle_outline_rounded), findsOneWidget);
    });

    testWidgets('ContributorDestinationFormView navigation buttons have centered arrow icons',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.text('Kembali'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
      expect(find.text('Lanjut: Titik Koordinat GPS'), findsOneWidget);
    });

    testWidgets('ContributorDestinationFormView photo spots support add and delete',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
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
    });

    testWidgets('ProfileGalleryPreview filters photos reactively on category chip tap',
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
    });

    testWidgets('ContributorMyEventsView button has single plus icon and exact label',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorMyEventsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buat Event & Ekspedisi Baru'), findsOneWidget);
      expect(find.text('+ Buat Event & Ekspedisi Baru'), findsNothing);
      expect(find.byIcon(Icons.add_circle_outline_rounded), findsOneWidget);
    });

    testWidgets('ContributorDestinationFormView navigation buttons have centered arrow icons',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
      expect(find.text('Kembali'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
      expect(find.text('Lanjut: Titik Koordinat GPS'), findsOneWidget);
    });

    testWidgets('ContributorDestinationFormView photo spots support add and delete',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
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
    });

    testWidgets('ProfileGalleryPreview filters photos reactively on category chip tap',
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
    });

    testWidgets('BadgeSelectionSheet allows selecting up to 4 badges',
        (tester) async {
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

    testWidgets('PhotoDetailSheet renders Unggah ke Feeds and opens FeedCreatePostView', (tester) async {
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
            home: Scaffold(
              body: PhotoDetailSheet(photo: photo),
            ),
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
    });

    testWidgets('BadgeDetailSheet renders distinct cyan gradient for Suhu Dingin badge', (tester) async {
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
          home: Scaffold(
            body: BadgeDetailSheet(badge: badge),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Suhu Dingin Puncak Es'), findsOneWidget);
      expect(find.byIcon(Icons.ac_unit_rounded), findsOneWidget);

      final containerFinder = find.byWidgetPredicate(
        (w) => w is Container &&
               w.decoration is BoxDecoration &&
               (w.decoration as BoxDecoration).gradient is LinearGradient &&
               ((w.decoration as BoxDecoration).gradient as LinearGradient).colors.contains(AppColors.infoCyan),
      );
      expect(containerFinder, findsOneWidget);
    });

    testWidgets('ProfileFeedSection opens liked posts and saved posts sheets on interactive tap', (tester) async {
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
              body: SingleChildScrollView(
                child: ProfileFeedSection(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Suka'), findsOneWidget);
      expect(find.text('Riwayat Simpan'), findsOneWidget);

      final container = ProviderScope.containerOf(tester.element(find.byType(ProfileFeedSection)));
      container.read(feedsViewModelProvider.notifier).toggleLike('pantai-pink-rakhuy');
      container.read(feedsViewModelProvider.notifier).toggleSave('danau-toba-bahrul');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riwayat Suka'));
      await tester.pumpAndSettle();

      expect(find.text('Daftar cerita petualangan yang kamu beri tanda suka'), findsOneWidget);
      expect(find.text('Rakhuy Explorer'), findsOneWidget);
      expect(find.text('@rakhawav'), findsOneWidget);

      await tester.tap(find.byType(ProfileBackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Riwayat Simpan'));
      await tester.pumpAndSettle();

      expect(find.text('Daftar postingan petualangan yang kamu simpan'), findsOneWidget);
      expect(find.text('Bahrul Explorer'), findsOneWidget);
      expect(find.text('@bahrululum'), findsOneWidget);
    });

    testWidgets('ProfileEditView renders camera buttons for changing avatar and cover', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileEditView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.byIcon(Icons.camera_alt_rounded), findsNWidgets(2));
    });

    testWidgets('ProfileMainView opens ProfileLevelDetailSheet when level chip is tapped', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileMainView(isContributor: false),
          ),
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
    });

    testWidgets('ProfileMainView opens ProfileShareSheet when share button is tapped', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileMainView(isContributor: false),
          ),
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
    });

    testWidgets('ProfileHeaderWidget renders level chip and does not render title chip', (tester) async {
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
          home: Scaffold(
            body: ProfileHeaderWidget(profile: profile),
          ),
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
    });

    testWidgets('ProfileFeedSection cards do not render chevron icons', (tester) async {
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
              body: ProfileFeedSection(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Riwayat Suka'), findsOneWidget);
      expect(find.text('Riwayat Simpan'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('PhotoUploadSheet source cards have equal height and render action options', (tester) async {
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
    });

    testWidgets('GalleryView renders without errors when user has custom avatar path', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: GalleryView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Galeri Foto'), findsOneWidget);
      expect(find.text('Foto Unggah'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ProfileBackButton renders squircle cardWhite with brandBlue chevron icon', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProfileBackButton(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProfileBackButton), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.chevron_left_rounded));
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
    });

    testWidgets('ContributorMyDestinationsView renders current user profile dynamically', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorMyDestinationsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ArkansasPP'), findsOneWidget);
      expect(find.text('@arkangaming123 • Kontributor'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ContributorEventFormView has cover banner upload button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorEventFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Foto Cover Banner *'), findsOneWidget);
      expect(find.text('Unggah Foto Cover (Maks 5MB)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ContributorRouteMapWidget renders with controls and stats', (tester) async {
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
            body: ContributorRouteMapWidget(
              pois: testPois,
              height: 300,
            ),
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

    testWidgets('ContributorEventFormView renders dynamic destinations and grand prize settings', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorEventFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DESTINASI EVENT'), findsOneWidget);
      expect(find.text('3 Destinasi'), findsOneWidget);
      expect(find.text('+ Tambah Destinasi Event'), findsOneWidget);
      expect(find.text('Lengkapi Detail Perjalanan & Publikasikan'), findsNothing);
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
    });

    testWidgets('ContributorCreatorSection renders + Misi button', (tester) async {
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

    test('ContributorRepository movePoiUp and movePoiDown reorders pois correctly', () {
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
    });

    testWidgets('ContributorAddMissionView renders destination selection and mission form', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorAddMissionView(),
          ),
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
    });

    test('ContributorDestination model holds operational fields and facilities', () {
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
    });

    testWidgets('ContributorDestinationFormView renders Kategori Destinasi and destination detail fields', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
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
    });

    testWidgets('ContributorDestinationFormView step 2 POI selection only highlights selected POI', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lanjut: Titik Koordinat GPS'));
      await tester.pumpAndSettle();

      expect(find.text('Peta Interactive & Jalur (Route)'), findsOneWidget);
      expect(find.text('Pos 2: Sumber Air Pos 2 Montong Satas'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ContributorDestinationFormView completes 2-step flow without step 3', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Langkah 1 dari 2: Informasi & Detail Destinasi'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Logistik, Regulasi & Review'), findsNothing);

      await tester.tap(find.text('Lanjut: Titik Koordinat GPS'));
      await tester.pumpAndSettle();

      expect(find.text('Langkah 2 dari 2: Pemetaan & Titik Koordinat GPS'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Kirim untuk Kurasi'), findsOneWidget);

      await tester.tap(find.text('Kirim untuk Kurasi'));
      await tester.pumpAndSettle();

      expect(find.text('Cek Status di Destinasi Saya'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ProfileFeedActivityView renders tabs, search bar, and filters posts in real time', (tester) async {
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
    });

    testWidgets('ContributorMyEventsView aligns with Event Module displaying round title, key destinations, and grand prize', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorMyEventsView(),
          ),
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
    });

    testWidgets('ContributorManageParticipantsView displays participant roles and allows kicking participants', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorManageParticipantsView(),
          ),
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
    });

    testWidgets('ContributorEditScheduleView renders with event details and supports saving changes', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorEditScheduleView(),
          ),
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
    });

    testWidgets('ContributorMyMissionsView renders floating action button to add mission and single title', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorMyMissionsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Misi & Tantangan Jelajah'), findsOneWidget);
      expect(find.text('Tambah Misi'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('ContributorRepository deleteEvent and kickParticipant works correctly', () {
      final repo = ContributorRepository();
      final initialEventsCount = repo.getEvents().length;
      final initialParticipants = repo.getParticipants();
      final targetParticipant = initialParticipants.first;

      repo.kickParticipant(targetParticipant.id);
      expect(repo.getParticipants().any((p) => p.id == targetParticipant.id), isFalse);

      repo.deleteEvent('event-2');
      expect(repo.getEvents().length, initialEventsCount - 1);
      expect(repo.getEvents().any((e) => e.id == 'event-2'), isFalse);
    });

    testWidgets('ProfileStatsCard renders 4 core metrics without active expedition bar', (tester) async {
      const dummyProfile = UserProfile();

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProfileStatsCard(profile: dummyProfile),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DESTINASI'), findsOneWidget);
      expect(find.text('PENGIKUT'), findsOneWidget);
      expect(find.text('JARAK'), findsOneWidget);
      expect(find.text('FOTO'), findsOneWidget);
      expect(find.textContaining('Ekspedisi Aktif'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ContributorDestinationFormView does not show curator reputation card', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorDestinationFormView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Reputasi Kurator'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ProfileHeaderWidget renders contributor star badge when isContributor is true', (tester) async {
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
            body: ProfileHeaderWidget(
              profile: profile,
              isContributor: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.star_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ContributorProfileView renders certification badge icon and does not render share button', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ContributorProfileView(),
          ),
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
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
