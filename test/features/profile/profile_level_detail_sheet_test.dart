import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/core/utils/level_formula.dart';
import 'package:viaja_app/features/home/domain/models/user_progress.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_info_sheets.dart';

void main() {
  testWidgets(
    'ProfileLevelDetailSheet renders without overflow at 360x740 and hides close icon',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final totalXp = LevelFormula.totalXpToReach(17) + 4420;
      final xp = UserProgress.fromTotalXp(totalXp);
      final profile = UserProfile(
        id: '1',
        name: 'Fikri Penjelajah',
        username: 'fikri',
        level: xp.level,
        levelTitle: 'Level 17 Wanderer',
        xp: totalXp,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 740),
              viewPadding: EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        ProfileLevelDetailSheet.show(context, profile),
                    child: const Text('Buka Level'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Level'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Rincian Level & Progres XP'), findsOneWidget);
      expect(find.text('Level 17 Wanderer'), findsOneWidget);
      expect(find.text('${xp.currentXp} / ${xp.nextLevelXp} XP'), findsOneWidget);
      expect(find.text('Progres Menuju Level ${xp.level + 1}'), findsOneWidget);
      expect(find.text('Cara Memperoleh XP'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    },
  );

  testWidgets(
    'ProfileLevelDetailSheet handles 1.3x text scaling at 360px width without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final totalXp = LevelFormula.totalXpToReach(17) + 4420;
      final xp = UserProgress.fromTotalXp(totalXp);
      final profile = UserProfile(
        id: '1',
        name: 'Fikri Penjelajah',
        username: 'fikri',
        level: xp.level,
        levelTitle: 'Level 17 Wanderer',
        xp: totalXp,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 740),
              textScaler: TextScaler.linear(1.3),
              viewPadding: EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: ProfileLevelDetailSheet(profile: profile),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Level 17 Wanderer'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsNothing);
    },
  );
}
