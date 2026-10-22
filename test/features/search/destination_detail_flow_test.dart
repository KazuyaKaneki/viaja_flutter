import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/write_review_view.dart';

void main() {
  testWidgets(
    'DestinationDetailView renders Mulai Eksplorasi bottom bar and share button',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: DestinationDetailView(destinationId: 'candi-borobudur'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mulai Eksplorasi'), findsOneWidget);
      expect(
        find.widgetWithIcon(ElevatedButton, Icons.navigation_rounded),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.share_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.share_rounded));
      await tester.pump();

      expect(find.text('Tautan destinasi berhasil disalin!'), findsOneWidget);

      await tester.tap(find.text('Mulai Eksplorasi'));
      await tester.pumpAndSettle();

      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    },
  );

  testWidgets(
    'WriteReviewView renders camera and gallery options in photo sheet',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(searchViewModelProvider.notifier)
          .beginReview('candi-borobudur');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: WriteReviewView(destinationId: 'candi-borobudur'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addPhotoFinder = find.byIcon(Icons.add_photo_alternate_outlined);
      expect(addPhotoFinder, findsOneWidget);

      await tester.tap(addPhotoFinder);
      await tester.pumpAndSettle();

      expect(find.text('Kamera'), findsOneWidget);
      expect(find.text('Galeri'), findsOneWidget);
      expect(find.byIcon(Icons.photo_camera_outlined), findsOneWidget);
      expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);
    },
  );
}
