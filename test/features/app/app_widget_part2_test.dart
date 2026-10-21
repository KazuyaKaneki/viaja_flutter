import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'DestinationDetailView renders Borobudur with full Figma layout, active mission card, weather, and reviews',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DestinationDetailView(destinationId: 'candi-borobudur'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Detail Destinasi'), findsOneWidget);
      expect(find.text('IKON NUSANTARA'), findsOneWidget);
      expect(find.text('Candi Borobudur'), findsOneWidget);
      expect(find.text('4.9'), findsOneWidget);
      expect(find.text('Buka Hari Ini'), findsOneWidget);
      expect(find.text('Tiket Reguler'), findsOneWidget);
      expect(find.text('MISI WAYPOINT AKTIF'), findsOneWidget);
      expect(find.text('+1.200 XP'), findsOneWidget);
      expect(find.text('Tantangan Borobudur'), findsOneWidget);
      expect(find.text('26°C'), findsOneWidget);
      expect(find.text('Waktu terbaik: 06:30 - 09:00 WIB'), findsOneWidget);
      expect(find.text('INDEKS UV'), findsOneWidget);
      expect(find.text('Rendah (2)'), findsOneWidget);
      expect(find.text('Tentang Destinasi'), findsOneWidget);
      expect(find.text('Baca Selengkapnya'), findsOneWidget);

      await tester.ensureVisible(find.text('Baca Selengkapnya'));
      await tester.tap(find.text('Baca Selengkapnya'));
      await tester.pumpAndSettle();
      expect(find.text('Tutup'), findsOneWidget);

      expect(find.text('Fasilitas & Akses'), findsOneWidget);
      expect(find.text('Lengkap & Terawat'), findsOneWidget);
      expect(find.text('Pernah ke Candi?'), findsOneWidget);
      expect(find.text('Tulis Ulasan'), findsOneWidget);
      expect(find.text('Ulasan Penjelajah'), findsOneWidget);
      expect(find.text('Arkancung123'), findsOneWidget);
      expect(find.text('Level 12 Wayfarer'), findsOneWidget);
    },
  );

  testWidgets(
    'DestinationDetailView hides mission card and displays empty state for reviews when not present',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DestinationDetailView(destinationId: 'pink-beach'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Detail Destinasi'), findsOneWidget);
      expect(find.text('Pantai Pink & Pulau Komodo'), findsOneWidget);
      expect(find.text('MISI WAYPOINT AKTIF'), findsNothing);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DestinationDetailView(destinationId: 'ranu-kumbolo'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Belum ada ulasan untuk destinasi ini.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'DestinationDetailView renders cleanly on 360dp width screen without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DestinationDetailView(destinationId: 'candi-borobudur'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Detail Destinasi'), findsOneWidget);
      expect(find.text('Candi Borobudur'), findsOneWidget);
    },
  );

  testWidgets(
    'DestinationDetailView favorite button toggles favorite state and renders long name on 360dp',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: DestinationDetailView(destinationId: 'ranu-kumbolo'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ranu Kumbolo / Gunung Semeru'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(
        container
            .read(searchViewModelProvider)
            .favorites
            .contains('ranu-kumbolo'),
        true,
      );

      await tester.tap(find.byIcon(Icons.favorite_rounded));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      expect(
        container
            .read(searchViewModelProvider)
            .favorites
            .contains('ranu-kumbolo'),
        false,
      );
    },
  );

  testWidgets(
    'MainNavigationScaffold bottom navbar slides and toggles active/inactive icon states',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: MainNavigationScaffold())),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.home_rounded), findsOneWidget);
      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
      expect(find.byIcon(Icons.groups_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_outline_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.map_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.map_rounded), findsOneWidget);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.flag_outlined).last);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.flag_rounded), findsOneWidget);
      expect(find.byIcon(Icons.map_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.groups_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.groups_rounded), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    },
  );
}
