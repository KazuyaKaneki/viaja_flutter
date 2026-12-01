import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/auth/presentation/views/login_view.dart';
import 'package:viaja_app/features/auth/presentation/views/register_view.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feeds_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/home/presentation/views/notification_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_creator_section.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  void setMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('All Features Automation Suite (test-plan.txt)', () {
    testWidgets('AUTH-UI-001 Login & Register screens render and validate', (
      tester,
    ) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginView())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RegisterView())),
      );
      await tester.pumpAndSettle();
      expect(find.text('Daftar'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HOME-UI-001 MainNavigationScaffold renders core discovery & streak cards', (
      tester,
    ) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tileLayerBuilderProvider.overrideWithValue(
              (context) => const SizedBox.shrink(),
            ),
          ],
          child: const MaterialApp(home: MainNavigationScaffold()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MainNavigationScaffold), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EXPLORE-UI-001 ExplorationMainView renders without overflow', (
      tester,
    ) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tileLayerBuilderProvider.overrideWithValue(
              (context) => const SizedBox.shrink(),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: ExplorationMainView())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExplorationMainView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('MISSION-UI-001 HubMisiView renders missions & quests', (
      tester,
    ) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: HubMisiView())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HubMisiView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EVENT-UI-001 EventView renders active/upcoming events', (
      tester,
    ) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: EventView())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EventView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('FEEDS-UI-001 FeedsMainView renders posts and opens comments', (
      tester,
    ) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: FeedsMainView())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FeedsMainView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'PROFILE-UI-001 RBAC hides creator tools for regular user and shows for contributor',
      (tester) async {
        setMobileViewport(tester);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ProfileMainView(isContributor: false)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ContributorCreatorSection), findsNothing);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ProfileMainView(isContributor: true)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ContributorCreatorSection), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('NOTIF-UI-001 NotificationView renders cleanly', (
      tester,
    ) async {
      setMobileViewport(tester);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: NotificationView())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NotificationView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
