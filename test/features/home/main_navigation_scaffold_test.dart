import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
}
