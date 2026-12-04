import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/data/repositories/scan_qr_repository.dart';
import 'package:viaja_app/features/home/presentation/view_models/hub_misi_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/scan_qr_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/auth_view_model.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/auth/presentation/views/verify_email_view.dart';
import 'package:viaja_app/features/home/domain/models/destination_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/views/permissions/location_permission_view.dart';
import 'package:viaja_app/features/home/presentation/views/scan_qr_view.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_nearby_map_widget.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_recommendations_widget.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_tab.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_view_mode.dart';
import 'package:viaja_app/features/exploration/presentation/view_models/exploration_view_model.dart';

import '../../helpers/fake_auth_repository.dart';
import 'fakes/fake_scan_qr_scanner.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('RegisterView displays Daftar button and Masuk link', (
    WidgetTester tester,
  ) async {
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      originalOnError?.call(details);
    };
    addTearDown(() => FlutterError.onError = originalOnError);

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: RegisterView())),
    );
    await tester.pump();

    expect(
      find.widgetWithText(ElevatedButton, 'Daftar Sekarang'),
      findsOneWidget,
    );
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('VerifyEmailView continue navigates to LocationPermissionView', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);
    final authNotifier = container.read(authViewModelProvider.notifier);
    authNotifier.toggleAgreeTerms();
    await authNotifier.register(
      fullName: 'Penjelajah',
      email: 'penjelajah@viaja.id',
      password: 'Rahasia123',
      confirmPassword: 'Rahasia123',
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: VerifyEmailView(email: 'penjelajah@viaja.id'),
        ),
      ),
    );
    await tester.pump();

    final otpFields = find.byType(TextField);
    expect(otpFields, findsNWidgets(6));
    for (var i = 0; i < 6; i++) {
      await tester.enterText(otpFields.at(i), '${i + 1}');
    }
    await tester.pump();

    final verifyButton = find.text('Verifikasi Email');
    expect(verifyButton, findsOneWidget);
    await tester.tap(verifyButton);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    final continueBtn = find.text('Lanjutkan');
    expect(continueBtn, findsOneWidget);
    await tester.tap(continueBtn);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.byType(LocationPermissionView), findsOneWidget);
  });

  testWidgets('ScanQrView toggles flash and allows manual code input', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...scanQrTestOverrides(FakeScanQrScanner()),
          scanQrRepositoryProvider.overrideWithValue(
            const MockScanQrRepository(),
          ),
        ],
        child: const MaterialApp(home: ScanQrView()),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(Icons.flash_off_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.flash_off_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.flash_on_rounded), findsOneWidget);

    final manualButton = find.text('Kode Manual');
    expect(manualButton, findsOneWidget);
    await tester.tap(manualButton);
    await tester.pumpAndSettle();

    expect(find.text('Masukkan Kode Manual'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'POS123');
    await tester.tap(find.text('Validasi & Check-in'));
    await tester.pumpAndSettle();

    // Manual codes are event post codes: they belong to the Event page.
    expect(find.text('Check-in Pos Berhasil!'), findsNothing);
    expect(find.text(ScanQrViewModel.eventPostMessage), findsOneWidget);
  });

  testWidgets('HomeNearbyMapWidget opens map exploration', (
    WidgetTester tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: HomeNearbyMapWidget())),
      ),
    );
    await tester.pump();

    final openMapText = find.text('Buka Peta →');
    expect(openMapText, findsOneWidget);
    await tester.tap(openMapText);
    await tester.pump();

    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
  });

  testWidgets(
    'HomeRecommendationsWidget Lihat Semua opens the exploration list',
    (WidgetTester tester) async {
      const items = [
        DestinationItem(
          id: 'dest_test_1',
          title: 'Candi Prambanan',
          location: 'Klaten, Jawa Tengah',
          rating: 4.8,
          xpReward: 150,
          imagePath: 'assets/images/destination_lawang_sewu.png',
          category: 'Budaya',
        ),
      ];

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(explorationViewModelProvider.notifier)
          .setSearchQuery('Candi');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: HomeRecommendationsWidget(items: items)),
          ),
        ),
      );
      await tester.pump();

      final seeAll = find.text('Lihat Semua →');
      expect(seeAll, findsOneWidget);
      await tester.tap(seeAll);
      await tester.pumpAndSettle();
      final exploration = container.read(explorationViewModelProvider);
      expect(exploration.viewMode, ExplorationViewMode.list);
      expect(exploration.tab, ExplorationTab.nearest);
      expect(exploration.searchQuery, isEmpty);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
    },
  );

  testWidgets('HubMisiView switches to tab 1 on Lanjutkan Misi tap', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'session_has_seen_onboarding': true,
      'session_is_logged_in': true,
      'session_access_token': 'tok-1',
      'session_user_id': '1',
    });
    final client = MockClient((request) async {
      if (request.url.path == '/api/destinations') {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 12,
                'name': 'Rawa Pening',
                'city': 'Semarang',
                'province': 'Jawa Tengah',
                'latitude': -7.2857,
                'longitude': 110.4372,
              },
            ],
            'current_page': 1,
            'last_page': 1,
          }),
          200,
        );
      }
      if (request.url.path == '/api/gamification/quests') {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '3',
                'title': 'Jejak Rawa Pening',
                'subtitle': 'Rawa Pening',
                'xp_reward': 350,
                'current_progress': 1,
                'max_progress': 3,
                'is_completed': false,
                'duration_minutes': 60,
                'waypoint_count': 3,
                'difficulty': 'medium',
                'is_locked': false,
                'destination_id': 12,
                'destination_name': 'Rawa Pening',
                'city': 'Semarang',
                'province': 'Jawa Tengah',
                'region_id': 'semarang',
                'region_name': 'Semarang, Jawa Tengah',
                'latitude': -7.2857,
                'longitude': 110.4372,
              },
            ],
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'data': []}), 200);
    });
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(
          ApiClient(client: client, baseUrl: 'http://fake.local'),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(sessionProvider.future);
    await container.read(destinationDirectoryProvider.notifier).refresh();
    await container.read(hubMisiViewModelProvider.notifier).refresh();

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: HubMisiView(showBackButton: false)),
        ),
      ),
    );
    await tester.pump();

    final continueBtn = find.text('Lanjutkan Misi');
    await tester.dragUntilVisible(
      continueBtn,
      find.byType(SingleChildScrollView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(continueBtn, findsOneWidget);
    await tester.tap(continueBtn);
    await tester.pump();

    expect(container.read(homeViewModelProvider).selectedNavIndex, 1);
  });
}
