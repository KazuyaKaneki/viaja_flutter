import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_photo_gallery_view.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_detail_sheet.dart';

ExplorationDestination _destination({
  String? cover,
  List<String> gallery = const [],
}) {
  final photos = ExplorationDestination(
    id: 'srv-1',
    name: 'QA Desa Adat Uji',
    category: ExplorationCategory.wisataBudaya,
    latitude: -7.05,
    longitude: 110.43,
    rating: 0,
    reviewCount: 0,
    xpReward: 150,
    isOpen: false,
    openingHours: '',
    ticketPrice: 'Belum ada info',
    address: 'Semarang',
    description: '',
    assetPath: cover,
    galleryUrls: gallery,
  );
  return photos.copyWith(photosCount: photos.photoUrls.length);
}

Future<void> _pumpSheet(
  WidgetTester tester,
  ExplorationDestination destination,
) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  final controller = DraggableScrollableController();

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: ExplorationDetailSheet(
            destination: destination,
            isAtLocation: false,
            sheetController: controller,
            onClose: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  final banner = find.byKey(const ValueKey('detail-sheet-compact-banner'));

  testWidgets('compact sheet shows the cover as a banner', (tester) async {
    await _pumpSheet(
      tester,
      _destination(cover: 'https://example.test/storage/cover.jpg'),
    );

    expect(banner, findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: banner, matching: find.byType(Image)),
    );
    expect(image.image, isA<NetworkImage>());
    expect(
      (image.image as NetworkImage).url,
      'https://example.test/storage/cover.jpg',
    );
  });

  testWidgets('compact sheet shows a placeholder without a cover URL', (
    tester,
  ) async {
    await _pumpSheet(tester, _destination());

    expect(banner, findsOneWidget);
    expect(
      find.descendant(of: banner, matching: find.byType(Image)),
      findsNothing,
    );
    expect(
      find.descendant(of: banner, matching: find.byIcon(Icons.image_outlined)),
      findsOneWidget,
    );
    expect(find.text('0 Foto'), findsNothing);
  });

  testWidgets(
    'photo count is cover plus gallery and the banner opens the gallery',
    (tester) async {
      await _pumpSheet(
        tester,
        _destination(
          cover: 'https://example.test/storage/cover.jpg',
          gallery: const [
            'https://example.test/storage/g1.jpg',
            'https://example.test/storage/g2.jpg',
          ],
        ),
      );

      expect(find.text('3 Foto'), findsOneWidget);

      await tester.tap(banner);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(ExplorationPhotoGalleryView), findsOneWidget);
      expect(find.text('3 foto'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);
    },
  );

  test('RemoteDestination reads visual_spots into gallery URLs', () {
    final remote = RemoteDestination.fromJson({
      'id': 31,
      'name': 'QA Desa Adat Uji',
      'cover_image_url': 'https://example.test/storage/cover.jpg',
      'visual_spots': [
        {'title': 'Foto 1', 'image_url': 'https://example.test/storage/g1.jpg'},
        {'title': 'Foto 2', 'image_url': 'https://example.test/storage/g2.jpg'},
        {'title': 'Tanpa foto'},
      ],
    });

    expect(remote.galleryUrls, [
      'https://example.test/storage/g1.jpg',
      'https://example.test/storage/g2.jpg',
    ]);
    expect(remote.photoCount, 3);
  });

  test('RemoteDestination without photos counts zero', () {
    final remote = RemoteDestination.fromJson({'id': 1, 'name': 'Kosong'});

    expect(remote.galleryUrls, isEmpty);
    expect(remote.photoCount, 0);
  });

  testWidgets(
    'D22: shows Destinasi sedang tutup banner before Check-in Sekarang when closed with known hours',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const closedKnown = ExplorationDestination(
        id: 'srv-1',
        name: 'Candi Tutup',
        category: ExplorationCategory.wisataBudaya,
        latitude: -7.05,
        longitude: 110.43,
        rating: 4.5,
        reviewCount: 10,
        xpReward: 150,
        isOpen: false,
        openingHours: '08:00-17:00',
        ticketPrice: 'Rp 10.000',
        address: 'Semarang',
        description: '',
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(userLocationProvider.notifier).simulateAt(-7.05, 110.43);
      final controller = DraggableScrollableController();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: ExplorationDetailSheet(
                destination: closedKnown,
                isAtLocation: true,
                sheetController: controller,
                onClose: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('detail-sheet-closed-warning-banner')),
        findsOneWidget,
      );
      expect(find.text('Destinasi sedang tutup'), findsOneWidget);
      final checkInButton = tester.widget<ElevatedButton>(
        find.byKey(const ValueKey('detail-sheet-checkin-now-button')),
      );
      expect(checkInButton.onPressed, isNotNull);
    },
  );
}
