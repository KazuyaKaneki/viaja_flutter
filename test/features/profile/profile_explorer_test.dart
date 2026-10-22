import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/mission_history/presentation/views/mission_history_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_edit_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/profile_explorer/profile_travel_odometer.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/profile/presentation/views/badges_list_view.dart';
import 'package:viaja_app/features/profile/presentation/views/followers_view.dart';
import 'package:viaja_app/features/profile/presentation/views/profile_main_view.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_detail_sheet.dart';
import 'package:viaja_app/features/profile/presentation/widgets/badge_trail_section.dart';

void main() {
  void useView(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<ProviderContainer> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 2400),
  }) async {
    useView(tester, size);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: child),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  group('mission badges in the collection', () {
    test('completed missions become unlocked mission badges', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final state = container.read(profileViewModelProvider);
      final missions = state.badgesInCategory(BadgeCategory.mission);
      expect(missions, hasLength(6));
      expect(missions.every((b) => b.isUnlocked), isTrue);
      final kotaLama = state.badgeById('kota-lama-penjelajah')!;
      expect(kotaLama.name, 'Kota Lama');
      expect(kotaLama.subtitle, 'Penjelajah Kolonial');
      expect(kotaLama.completionDate, '28 Sep 2026');
      expect(kotaLama.requirements, hasLength(4));
    });
  });

  for (final width in [360.0, 390.0]) {
    testWidgets('explorer profile renders at ${width.toInt()}px', (
      tester,
    ) async {
      await pump(tester, const ProfileMainView(), size: Size(width, 2400));
      expect(
        find.byKey(const ValueKey('profile-explorer-id-card')),
        findsOneWidget,
      );
      expect(find.text('PASPOR PENJELAJAH VIAJA'), findsOneWidget);
      expect(find.text('ODOMETER PERJALANAN'), findsOneWidget);
      expect(
        find.textContaining('perjalanan Jakarta–Surabaya'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('luggage tag opens followers', (tester) async {
    await pump(tester, const ProfileMainView());
    await tester.tap(find.byKey(const ValueKey('profile-tag-followers')));
    await tester.pumpAndSettle();
    expect(find.byType(FollowersView), findsOneWidget);
  });

  testWidgets('badge journal shows mission patches and links history', (
    tester,
  ) async {
    await pump(tester, const BadgesListView(), size: const Size(360, 6000));
    expect(find.byType(BadgeTrailSection), findsWidgets);
    expect(find.text('Lencana Misi'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('badge-patch-kota-lama-penjelajah')),
      findsOneWidget,
    );
    expect(find.text('Koleksi Terbuka'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(const ValueKey('badge-patch-kota-lama-penjelajah')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BadgeDetailSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BadgeDetailSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat Misi →'));
    await tester.pumpAndSettle();
    expect(find.byType(MissionHistoryView), findsOneWidget);
  });

  testWidgets('mission history badge opens the same badge detail', (
    tester,
  ) async {
    await pump(tester, const MissionHistoryView(), size: const Size(390, 900));
    await tester.tap(
      find.byKey(const ValueKey('mission-history-entry-kota-lama-jejak')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mission-history-badge-link')));
    await tester.pumpAndSettle();
    expect(find.byType(BadgeDetailSheet), findsOneWidget);
    expect(find.textContaining('Kota Lama'), findsWidgets);
  });

  testWidgets('edit profile previews the passport while typing', (
    tester,
  ) async {
    await pump(tester, const ProfileEditView());
    expect(
      find.byKey(const ValueKey('profile-explorer-id-card')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('profile-explorer-cover-edit')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('profile-explorer-avatar-edit')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).first, 'Arkan Baru');
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('profile-explorer-id-card')),
        matching: find.text('Arkan Baru'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('other user profile uses the passport card and follow button', (
    tester,
  ) async {
    await pump(
      tester,
      const FeedOtherUserProfileView(userId: 'rakhuy'),
      size: const Size(600, 2400),
    );
    expect(
      find.byKey(const ValueKey('profile-explorer-id-card')),
      findsOneWidget,
    );
    expect(find.byType(ProfileTravelOdometer), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('profile-explorer-id-card')),
        matching: find.byType(ElevatedButton),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('badge texts contain no emoji', (tester) async {
    await pump(tester, const BadgesListView(), size: const Size(390, 6000));
    final emoji = RegExp(
      '[\u{2600}-\u{27BF}\u{1F000}-\u{1FAFF}\u{2B50}\u{2728}]',
      unicode: true,
    );
    List<String> emojiTexts() => tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where(emoji.hasMatch)
        .toList();
    expect(emojiTexts(), isEmpty);

    await tester.tap(
      find.byKey(const ValueKey('badge-patch-kota-lama-penjelajah')),
    );
    await tester.pumpAndSettle();
    expect(emojiTexts(), isEmpty);
    expect(find.text('Syarat Perolehan Lencana'), findsOneWidget);
  });
}
