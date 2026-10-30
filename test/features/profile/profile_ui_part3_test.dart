import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_feed_activity_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_creator_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_explorer_id_card.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_header_widget.dart';
import 'package:viaja_app/features/profile/presentation/views/contributor_profile_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_stats_card.dart';

void main() {
  group('Profile UI Widget Tests', () {
    testWidgets(
      'ProfileFeedActivityView renders tabs, search bar, and filters posts in real time',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: ProfileFeedActivityView(
                initialType: ProfileFeedActivityType.liked,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Riwayat Suka'), findsOneWidget);
        expect(find.text('Disukai'), findsOneWidget);
        expect(find.text('Disimpan'), findsOneWidget);
        expect(find.text('Postingan'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'TidakAdaPostinganXyz');
        await tester.pumpAndSettle();

        expect(find.text('Pencarian Tidak Ditemukan'), findsOneWidget);
        expect(find.text('Reset'), findsOneWidget);

        await tester.tap(find.text('Reset'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ProfileStatsCard renders 4 core metrics without active expedition bar',
      (tester) async {
        const dummyProfile = UserProfile();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: ProfileStatsCard(profile: dummyProfile)),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DESTINASI'), findsOneWidget);
        expect(find.text('PENGIKUT'), findsOneWidget);
        expect(find.text('JARAK'), findsOneWidget);
        expect(find.text('FOTO'), findsOneWidget);
        expect(find.textContaining('Ekspedisi Aktif'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ProfileHeaderWidget renders contributor star badge when isContributor is true',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const profile = UserProfile(
          id: 'user-1',
          name: 'ArkansasPP',
          username: 'arkangaming123',
          level: 14,
          isContributor: true,
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: ProfileHeaderWidget(profile: profile, isContributor: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.star_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContributorProfileView uses the same profile screen as every account',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ContributorProfileView()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Profil'), findsOneWidget);
        expect(find.text('Profile Kontributor'), findsNothing);
        expect(find.byTooltip('Bagikan Profil'), findsOneWidget);
        expect(find.byType(ProfileExplorerIdCard), findsOneWidget);
        expect(find.byType(ProfileHeaderWidget), findsNothing);
        expect(find.byType(ContributorCreatorSection), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
