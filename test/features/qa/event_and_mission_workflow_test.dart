import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/event/presentation/views/event_view.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/features/exploration/presentation/views/exploration_main_view.dart';
import 'package:viaja_app/features/home/presentation/views/hub_misi_view.dart';
import 'package:viaja_app/features/search/presentation/views/destination_detail_view.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  void setViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Event and Mission Workflow Automation', () {
    testWidgets('EVENT-WF-UI-001 EventView renders active/upcoming workflow cleanly', (
      tester,
    ) async {
      setViewport(tester);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: EventView())),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EventView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('MISSION-WF-UI-001 HubMisiView renders mission list and quests', (
      tester,
    ) async {
      setViewport(tester);
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: Scaffold(body: HubMisiView())),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HubMisiView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'MISSION-WF-UI-002 DestinationDetailView renders mission card for Borobudur',
      (tester) async {
        setViewport(tester);
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: DestinationDetailView(
                destinationId: DestinationCatalog.candiBorobudurId,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DestinationDetailView), findsOneWidget);
        expect(find.byKey(const ValueKey('mission-card-badge')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'MISSION-WF-UI-003 ExplorationMainView loads exploration & mission pins',
      (tester) async {
        setViewport(tester);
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
      },
    );
  });
}
