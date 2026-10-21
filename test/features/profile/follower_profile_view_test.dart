import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_travel_odometer.dart';

void main() {
  void useTallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('tapping a follower opens the full explorer profile', (
    tester,
  ) async {
    useTallView(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(profileViewModelProvider.notifier)
        .setFollowTab(FollowTab.followers);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: FollowersView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nadia Salsabila'));
    await tester.pumpAndSettle();

    expect(find.byType(FeedOtherUserProfileView), findsOneWidget);
    expect(find.text('Profil Penjelajah'), findsOneWidget);
    expect(find.byType(ProfileTravelOdometer), findsOneWidget);
    expect(find.text('Destinasi'), findsOneWidget);
    expect(find.text('Pengikut'), findsOneWidget);
    expect(find.text('ODOMETER PERJALANAN'), findsOneWidget);
    expect(find.text('Foto'), findsOneWidget);
    expect(find.text('NS'), findsOneWidget);
  });

  testWidgets('following from the explorer profile syncs with profile state', (
    tester,
  ) async {
    useTallView(tester);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final nadia = container
        .read(profileViewModelProvider)
        .followers
        .firstWhere((u) => u.id == 'user-nadia');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: FeedOtherUserProfileView(userId: nadia.id, follower: nadia),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ikuti'));
    await tester.pumpAndSettle();

    expect(
      container
          .read(profileViewModelProvider)
          .following
          .any((u) => u.id == 'user-nadia'),
      isTrue,
    );
  });

  testWidgets('feeds explorer profile uses the main profile stats card', (
    tester,
  ) async {
    useTallView(tester);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: FeedOtherUserProfileView(userId: 'rakhuy')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProfileTravelOdometer), findsOneWidget);
    expect(find.text('Foto'), findsOneWidget);
  });
}
