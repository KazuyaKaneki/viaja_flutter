import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/network_status_provider.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/home/presentation/views/main_navigation_scaffold.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('MainNavigationScaffold PopScope (D18)', () {
    testWidgets(
      'system back on non-Beranda tab switches to Beranda instead of popping, and allows pop on Beranda',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MainNavigationScaffold(),
                      ),
                    );
                  },
                  child: const Text('Push'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Push'));
        await tester.pumpAndSettle();
        expect(find.byType(MainNavigationScaffold), findsOneWidget);

        // Switch to Misi tab (index 2).
        container.read(homeViewModelProvider.notifier).setNavIndex(2);
        await tester.pumpAndSettle();
        expect(container.read(homeViewModelProvider).selectedNavIndex, 2);

        // Simulate system back button.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        // Still on MainNavigationScaffold, now on Beranda (index 0).
        expect(find.byType(MainNavigationScaffold), findsOneWidget);
        expect(container.read(homeViewModelProvider).selectedNavIndex, 0);

        // System back on Beranda pops the route.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(MainNavigationScaffold), findsNothing);
      },
    );
  });

  group('Bottom navigation bar (U-002 / D12)', () {
    const labels = ['Beranda', 'Jelajah', 'Misi', 'Feeds', 'Profil'];

    testWidgets(
      'shows all 5 visible labels with Semantics and >= 48x48 touch targets at 130% text scale without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final semanticsHandle = tester.ensureSemantics();

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 800),
                textScaler: TextScaler.linear(1.3),
              ),
              child: Scaffold(
                body: const SizedBox.expand(),
                bottomNavigationBar: MainBottomNavBar(
                  selectedIndex: 0,
                  onSelect: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        for (var i = 0; i < labels.length; i++) {
          final label = labels[i];
          final textFinder = find.text(label);
          expect(textFinder, findsOneWidget);

          final semanticsFinder = find.bySemanticsLabel(label);
          expect(semanticsFinder, findsOneWidget);

          final semanticsNode = tester.getSemantics(semanticsFinder);
          expect(semanticsNode.flagsCollection.isButton, isTrue);
          expect(
            semanticsNode.flagsCollection.isSelected.toBoolOrNull(),
            i == 0,
          );

          final targetBox = tester.getRect(semanticsFinder);
          expect(targetBox.width, greaterThanOrEqualTo(48));
          expect(targetBox.height, greaterThanOrEqualTo(48));
          expect(targetBox.top, greaterThan(650));

          final textRect = tester.getRect(textFinder);
          expect(textRect.left, greaterThanOrEqualTo(targetBox.left));
          expect(textRect.right, lessThanOrEqualTo(targetBox.right));
          expect(textRect.bottom, lessThanOrEqualTo(targetBox.bottom));
        }
        semanticsHandle.dispose();
      },
    );
  });

  group('Desktop keyboard shortcuts', () {
    testWidgets('Ctrl+1..5 switch tabs and Esc returns Home', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: MainNavigationScaffold()),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> pressCtrl(LogicalKeyboardKey key) async {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(key);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
      }

      await pressCtrl(LogicalKeyboardKey.digit2);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 1);

      await pressCtrl(LogicalKeyboardKey.digit5);
      expect(container.read(homeViewModelProvider).selectedNavIndex, 4);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(container.read(homeViewModelProvider).selectedNavIndex, 0);
    });
  });

  group('Offline banner (B-007 / D25)', () {
    testWidgets(
      'shows offline banner when networkStatusProvider is false and hides it when true',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: MainNavigationScaffold()),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Tidak ada koneksi, menampilkan data terakhir'),
          findsNothing,
        );

        container.read(networkStatusProvider.notifier).setOnline(false);
        await tester.pumpAndSettle();

        expect(
          find.text('Tidak ada koneksi, menampilkan data terakhir'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('offline-connection-banner')),
          findsOneWidget,
        );

        container.read(networkStatusProvider.notifier).setOnline(true);
        await tester.pumpAndSettle();

        expect(
          find.text('Tidak ada koneksi, menampilkan data terakhir'),
          findsNothing,
        );
      },
    );
  });
}
