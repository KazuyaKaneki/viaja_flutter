import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/widgets/app_search_bar.dart';
import 'package:viaja_app/core/widgets/app_search_header.dart';
import 'package:viaja_app/features/home/domain/models/home_state.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_main_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_not_found_view.dart';
import 'package:viaja_app/main.dart';

import 'features/home/fakes/fake_scan_qr_scanner.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App smoke test loads SplashView', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    expect(find.text('Viaja!'), findsOneWidget);
  });

  test('HomeViewModel toggles variations correctly', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(homeViewModelProvider).variation,
        HomeVariation.main);
    expect(container.read(homeViewModelProvider).isGpsEnabled, true);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.missingPermission);
    expect(container.read(homeViewModelProvider).variation,
        HomeVariation.missingPermission);
    expect(container.read(homeViewModelProvider).isGpsEnabled, false);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);
    expect(container.read(homeViewModelProvider).variation,
        HomeVariation.secondaryV2);
    expect(container.read(homeViewModelProvider).isGpsEnabled, true);
  });

  testWidgets('LocationPermissionView renders properly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LocationPermissionView(),
        ),
      ),
    );

    expect(find.text('Aktifkan Lokasi'), findsOneWidget);
    expect(find.text('Izinkan Lokasi'), findsOneWidget);
    expect(find.text('Nanti Saja'), findsOneWidget);
    expect(find.text('VIAJA QUEST'), findsOneWidget);
  });

  testWidgets('ScanQrView renders properly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: scanQrTestOverrides(FakeScanQrScanner()),
        child: const MaterialApp(
          home: ScanQrView(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Scan QR'), findsOneWidget);
    expect(find.text('Pindai Plakat'), findsOneWidget);
    expect(find.text('Menunggu kode...'), findsOneWidget);
    expect(find.text('Kode Manual'), findsOneWidget);
  });

  testWidgets('MainNavigationScaffold renders Home Main and Hub Misi tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MainNavigationScaffold(),
        ),
      ),
    );

    expect(find.text('ArkansasPP'), findsOneWidget);
    expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
    expect(find.text('Misi Harian'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.flag_outlined).last);
    await tester.pumpAndSettle();

    expect(find.text('Hub Misi'), findsOneWidget);
    expect(find.text('LIGA PERAK'), findsOneWidget);
  });

  testWidgets('NotificationView renders and filters categories',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: NotificationView(),
        ),
      ),
    );

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Semua (3)'), findsOneWidget);
    expect(find.text('Destinasi & Event'), findsOneWidget);
    expect(find.text('Sosial Media'), findsOneWidget);
    expect(find.text('Misi & XP'), findsOneWidget);
  });

  testWidgets('HubMisiView renders on 360dp width screen without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HubMisiView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hub Misi'), findsOneWidget);
    expect(find.text('LIGA PERAK'), findsOneWidget);
  });

  testWidgets(
      'Search header anti-geser: title and search bar positions match identically between SearchMainView and SearchEntryView',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SearchMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final titleMainPos = tester.getTopLeft(find.text('Pencarian Wisata'));
    final searchBarMainPos = tester.getTopLeft(find.byType(AppSearchBar));
    final headerMainRect = tester.getRect(find.byType(AppSearchHeader));

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SearchEntryView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final titleEntryPos = tester.getTopLeft(find.text('Pencarian Wisata'));
    final searchBarEntryPos = tester.getTopLeft(find.byType(AppSearchBar));
    final headerEntryRect = tester.getRect(find.byType(AppSearchHeader));
    final backButtonPos = tester.getTopLeft(find.byType(SearchBackButton));

    expect(titleMainPos.dy, titleEntryPos.dy);
    expect(searchBarMainPos.dy, searchBarEntryPos.dy);
    expect(searchBarMainPos.dx, searchBarEntryPos.dx);
    expect(headerMainRect.height, headerEntryRect.height);
    expect(backButtonPos.dx, searchBarEntryPos.dx);
  });

  testWidgets(
      'SearchMainView and SearchEntryView render on 360dp width screen without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SearchMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSearchHeader), findsOneWidget);
    expect(find.byType(AppSearchBar), findsOneWidget);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SearchEntryView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppSearchHeader), findsOneWidget);
    expect(find.byType(AppSearchBar), findsOneWidget);
    expect(find.byType(SearchBackButton), findsOneWidget);
  });

  testWidgets(
      'SearchMainView displays SearchNotFoundView when query has no matches, and hides sort tabs and category chips',
      (WidgetTester tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(searchViewModelProvider.notifier)
        .submitSearch('NonExistentPlace123');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(
            body: SearchMainView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SearchNotFoundView), findsOneWidget);
    expect(find.text('HASIL TIDAK DITEMUKAN'), findsOneWidget);
    expect(find.text('Destinasi tidak ditemukan'), findsOneWidget);
    expect(find.text('Reset Filter'), findsOneWidget);
    expect(find.text('Lihat Destinasi Populer'), findsOneWidget);
    expect(find.text('Pencarian Populer'), findsOneWidget);
    expect(find.text('Destinasi Terdekat'), findsNothing);
    expect(find.text('Gunung & Alam'), findsNothing);

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();

    expect(find.byType(SearchNotFoundView), findsNothing);
    expect(find.text('Destinasi Terdekat'), findsOneWidget);
    expect(find.text('Gunung & Alam (4)'), findsOneWidget);
  });

  testWidgets(
      'Home search flow opens SearchEntryView and replaces with standalone SearchMainView, back returns to Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MainNavigationScaffold(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Misi Harian'), findsOneWidget);

    await tester.tap(find.byType(AppSearchBar).first);
    await tester.pumpAndSettle();

    expect(find.byType(SearchEntryView), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Borobudur');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byType(SearchMainView), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsOneWidget);

    await tester.tap(find.byType(SearchBackButton));
    await tester.pumpAndSettle();

    expect(find.byType(SearchMainView), findsNothing);
    expect(find.text('Misi Harian'), findsOneWidget);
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
  });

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

    expect(find.text('Belum ada ulasan untuk destinasi ini.'), findsOneWidget);
  });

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
  });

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
        true);

    await tester.tap(find.byIcon(Icons.favorite_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    expect(
        container
            .read(searchViewModelProvider)
            .favorites
            .contains('ranu-kumbolo'),
        false);
  });

  testWidgets(
      'MainNavigationScaffold bottom navbar slides and toggles active/inactive icon states',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MainNavigationScaffold(),
        ),
      ),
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
  });
}

