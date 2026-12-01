import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_content_management_section.dart';
import 'package:viaja_app/features/profile/presentation/widgets/contributor_creator_section.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'regular user does not see contributor destination creation tools',
    (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: ProfileMainView(isContributor: false)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ContributorCreatorSection), findsNothing);
      expect(find.byType(ContributorContentManagementSection), findsNothing);
      expect(find.text('+ Destinasi'), findsNothing);
      expect(find.text('Ajukan sebagai Kontributor'), findsOneWidget);
    },
  );

  testWidgets('contributor sees contributor destination creation tools', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: ProfileMainView(isContributor: true)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ContributorCreatorSection), findsOneWidget);
    expect(find.byType(ContributorContentManagementSection), findsOneWidget);
    expect(find.text('+ Destinasi'), findsOneWidget);
    expect(find.text('Ajukan sebagai Kontributor'), findsNothing);
  });

  test('clearServerData resets isContributor to false', () {
    final repo = ProfileRepository(sampleData: false);
    repo.applyRemoteProfile(
      const RemoteProfile(
        id: '1',
        name: 'Kontributor',
        username: 'kontri',
        email: 'k@viaja.id',
        level: 1,
        levelTitle: 'Wayfarer',
        rankBadge: 'Bronze',
        xp: 0,
        destinationsCount: 0,
        followersCount: 0,
        followingCount: 0,
        isContributor: true,
      ),
    );
    expect(repo.getUserProfile().isContributor, isTrue);

    repo.clearServerData();
    expect(repo.getUserProfile().isContributor, isFalse);
  });
}
