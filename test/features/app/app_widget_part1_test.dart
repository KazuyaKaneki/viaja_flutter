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
import 'package:viaja_app/features/search/presentation/views/search_entry_view.dart';
import 'package:viaja_app/features/search/presentation/widgets/search_back_button.dart';
import 'package:viaja_app/main.dart';

import '../home/fakes/fake_scan_qr_scanner.dart';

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

    expect(container.read(homeViewModelProvider).variation, HomeVariation.main);
    expect(container.read(homeViewModelProvider).isGpsEnabled, true);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.missingPermission);
    expect(
      container.read(homeViewModelProvider).variation,
      HomeVariation.missingPermission,
    );
    expect(container.read(homeViewModelProvider).isGpsEnabled, false);

    container
        .read(homeViewModelProvider.notifier)
        .setVariation(HomeVariation.secondaryV2);
    expect(
      container.read(homeViewModelProvider).variation,
      HomeVariation.secondaryV2,
    );
    expect(container.read(homeViewModelProvider).isGpsEnabled, true);
  });

  testWidgets('LocationPermissionView renders properly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LocationPermissionView())),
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
        child: const MaterialApp(home: ScanQrView()),
      ),
    );
    await tester.pump();

    expect(find.text('Scan QR'), findsOneWidget);
    expect(find.text('Pindai Plakat'), findsOneWidget);
    expect(find.text('Menunggu kode...'), findsOneWidget);
    expect(find.text('Kode Manual'), findsOneWidget);
  });

  testWidgets('MainNavigationScaffold renders Home Main and Hub Misi tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: MainNavigationScaffold())),
    );

    expect(find.text('ArkansasPP'), findsOneWidget);
    expect(find.text('Berburu Cahaya Timur'), findsOneWidget);
    expect(find.text('Misi Harian'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.flag_outlined).last);
    await tester.pumpAndSettle();

    expect(find.text('Hub Misi'), findsOneWidget);
    expect(find.text('LIGA PERAK'), findsOneWidget);
  });

  testWidgets('NotificationView renders and filters categories', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: NotificationView())),
    );

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Semua (3)'), findsOneWidget);
    expect(find.text('Destinasi & Event'), findsOneWidget);
    expect(find.text('Sosial Media'), findsOneWidget);
    expect(find.text('Misi & XP'), findsOneWidget);
  });

  testWidgets('HubMisiView renders on 360dp width screen without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HubMisiView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hub Misi'), findsOneWidget);
    expect(find.text('LIGA PERAK'), findsOneWidget);
  });

  testWidgets(
    'SearchEntryView renders its header on a 360dp screen without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: SearchEntryView())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppSearchHeader), findsOneWidget);
      expect(find.byType(AppSearchBar), findsOneWidget);
      expect(find.byType(SearchBackButton), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(SearchBackButton)).dx,
        tester.getTopLeft(find.byType(AppSearchBar)).dx,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Home search opens SearchEntryView and back returns to Home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: MainNavigationScaffold())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Misi Harian'), findsOneWidget);

    await tester.tap(find.byType(AppSearchBar).first);
    await tester.pumpAndSettle();
    expect(find.byType(SearchEntryView), findsOneWidget);

    await tester.tap(find.byType(SearchBackButton));
    await tester.pumpAndSettle();

    expect(find.byType(SearchEntryView), findsNothing);
    expect(find.text('Misi Harian'), findsOneWidget);
  });
}
