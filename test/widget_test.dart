import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/search/presentation/views/search_main_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_not_found_view.dart';
import 'package:viaja_app/main.dart';

void main() {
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
      const MaterialApp(
        home: LocationPermissionView(),
      ),
    );

    expect(find.text('Aktifkan Lokasi'), findsOneWidget);
    expect(find.text('Izinkan Lokasi'), findsOneWidget);
    expect(find.text('Nanti Saja'), findsOneWidget);
    expect(find.text('VIAJA QUEST'), findsOneWidget);
  });

  testWidgets('ScanQrView renders properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ScanQrView(),
      ),
    );

    expect(find.text('Scan QR'), findsOneWidget);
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
    expect(find.text('Gunung & Alam (3)'), findsOneWidget);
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
}

