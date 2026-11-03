import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/widgets/app_logo.dart';
import 'package:viaja_app/features/auth/presentation/widgets/success_dialog.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/story_avatar.dart';
import 'package:viaja_app/features/home/presentation/views/home_states/home_main_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_friends_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_playful/home_friends_postcard.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_gallery_preview.dart';

class _OnlyOwnStoryViewModel extends FeedsViewModel {
  @override
  FeedsState build() {
    final base = super.build();
    return base.copyWith(stories: base.stories.take(1).toList());
  }
}

List<ProfilePhoto> _photos(int n) => [
  for (var i = 0; i < n; i++)
    ProfilePhoto(
      id: 'p$i',
      title: 'Foto $i',
      location: 'Lokasi $i',
      date: '2026',
      likesCount: i,
      imagePath: 'assets/images/destination_borobudur.png',
      categoryTag: 'Wisata Budaya',
    ),
];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Beranda tanpa menu cepat', () {
    testWidgets('HomeMainView tidak menampilkan Scan QR/Misi/Hadiah', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: HomeMainView())),
        ),
      );
      await tester.pump();

      expect(find.text('Scan QR'), findsNothing);
      expect(find.text('Hadiah'), findsNothing);
    });
  });

  group('Kotak Unggah ikut grid', () {
    Future<void> pump(WidgetTester tester, int n) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfileGalleryPreview(
              photos: _photos(n),
              selectedFilter: 'Semua Foto ($n)',
              onFilterSelected: (_) {},
              onViewAllTap: () {},
              onUploadTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();
    }

    // Foto tidak memuat gambar sungguhan; sel foto ditandai lewat ikon suka.
    for (final entry in {0: (0, 0), 1: (1, 0), 3: (0, 1), 4: (1, 1)}.entries) {
      testWidgets('${entry.key} foto: Unggah di kolom ${entry.value.$1}, '
          'baris ${entry.value.$2}', (tester) async {
        await pump(tester, entry.key);
        final upload = tester.getRect(find.text('Unggah Foto'));
        final hearts = find.byIcon(Icons.favorite);
        expect(hearts, findsNWidgets(entry.key));

        final cellSize = tester.getSize(find.byType(AspectRatio).first);
        final gridTopLeft = tester.getTopLeft(find.byType(AspectRatio).first);
        final col = ((upload.center.dx - gridTopLeft.dx) / (cellSize.width + 8))
            .floor();
        final row = ((upload.center.dy - gridTopLeft.dy) / (cellSize.height + 8))
            .floor();
        expect((col, row), entry.value);
      });
    }
  });

  group('Ukuran ikon dialog status', () {
    testWidgets('SuccessDialog memakai AppLogo.statusDialogSize', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: SuccessDialog(message: 'Login Berhasil!', onContinue: () {}),
        ),
      );
      await tester.pump();

      final logo = tester.widget<AppLogo>(
        find.descendant(
          of: find.byType(StatusDialogLogo),
          matching: find.byType(AppLogo),
        ),
      );
      expect(logo.size, AppLogo.statusDialogSize);
      expect(AppLogo.statusDialogSize, greaterThan(120));
      expect(
        tester.getSize(find.byType(StatusDialogLogo)).height,
        lessThan(AppLogo.statusDialogSize),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Story', () {
    Future<void> pumpFeeds(WidgetTester tester, {bool onlyOwn = false}) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            if (onlyOwn)
              feedsViewModelProvider.overrideWith(_OnlyOwnStoryViewModel.new),
          ],
          child: const MaterialApp(home: FeedsMainView()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Feeds: Tambah paling kanan setelah semua story teman', (
      tester,
    ) async {
      await pumpFeeds(tester);
      final tambah = tester.getCenter(find.text('Tambah')).dx;
      final avatars = find.byType(StoryAvatar);
      expect(avatars, findsWidgets);
      for (final e in avatars.evaluate()) {
        expect(tester.getCenter(find.byWidget(e.widget)).dx, lessThan(tambah));
      }
      final yourStory = tester.getCenter(find.text('Your Story')).dx;
      expect(yourStory, lessThan(tester.getCenter(avatars.at(1)).dx));
    });

    testWidgets('Feeds tanpa teman: Your Story lalu Tambah', (tester) async {
      await pumpFeeds(tester, onlyOwn: true);
      expect(find.byType(StoryAvatar), findsOneWidget);
      expect(
        tester.getCenter(find.text('Your Story')).dx,
        lessThan(tester.getCenter(find.text('Tambah')).dx),
      );
    });

    testWidgets('Beranda memakai StoryAvatar bersama', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: HomeFriendsWidget()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StoryAvatar), findsWidgets);
    });

    testWidgets('Beranda gaya playful memakai StoryAvatar bersama', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: HomeFriendsPostcard()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StoryAvatar), findsWidgets);
    });
  });
}
