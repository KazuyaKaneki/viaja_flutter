import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/widgets/daily_mission_section.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/home/presentation/view_models/daily_mission_view_model.dart';

void main() {
  testWidgets(
    'Bagikan opens create post and does not complete without posting',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: DailyMissionSection()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bagikan'));
      await tester.pumpAndSettle();
      expect(find.byType(FeedCreatePostView), findsOneWidget);

      Navigator.of(tester.element(find.byType(FeedCreatePostView))).pop();
      await tester.pumpAndSettle();

      final mission = container
          .read(dailyMissionProvider)
          .missions
          .firstWhere((m) => m.id == 'dm-3');
      expect(mission.isCompleted, isFalse);
      expect(find.text('Bagikan'), findsOneWidget);
    },
  );
}
