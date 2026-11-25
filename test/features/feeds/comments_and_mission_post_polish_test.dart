import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/exploration/presentation/widgets/exploration_mission_card.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_create_post_view.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_avatar.dart';
import 'package:viaja_app/features/feeds/presentation/widgets/feed_interaction_sheets.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'Komentar memakai @handle, tanpa outline biru story, dan tap avatar membuka profil lalu back kembali ke sheet',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final post = container.read(feedsViewModelProvider).posts.first;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: Consumer(
              builder: (context, ref, _) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => FeedInteractionSheets.showComments(
                      context: context,
                      ref: ref,
                      post: post,
                    ),
                    child: const Text('Buka Komentar'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Komentar'));
      await tester.pumpAndSettle();

      // Post header menampilkan @handle.
      final expectedPostHandle = post.handle.startsWith('@')
          ? post.handle
          : '@${post.handle}';
      expect(find.text(expectedPostHandle), findsOneWidget);

      // Tidak ada avatar dengan showStoryRing: true di sheet komentar.
      final avatars = tester.widgetList<FeedAvatar>(find.byType(FeedAvatar));
      expect(avatars, isNotEmpty);
      for (final avatar in avatars) {
        expect(avatar.showStoryRing, isFalse);
      }

      // Komentar menampilkan @handle dan tap avatar membuka FeedOtherUserProfileView.
      final comments =
          container.read(feedsViewModelProvider).commentsByPost[post.id] ??
          const <FeedComment>[];
      expect(comments, isNotEmpty);
      final firstComment = comments.first;
      expect(find.text(firstComment.displayHandle), findsWidgets);

      await tester.tap(
        find.byKey(ValueKey('comment-avatar-${firstComment.id}')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FeedOtherUserProfileView), findsOneWidget);

      // Back kembali ke sheet komentar tanpa merusak stack.
      Navigator.of(
        tester.element(find.byType(FeedOtherUserProfileView)),
      ).pop();
      await tester.pumpAndSettle();

      expect(find.byType(FeedOtherUserProfileView), findsNothing);
      expect(find.text('Komentar & Suka'), findsOneWidget);
    },
  );

  testWidgets(
    'FeedCreatePostView merender nama + Level badge tanpa overflow pada lebar 360dp dan menyembunyikan Lampirkan Misi Selesai pada post biasa',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const FeedCreatePostView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Lampirkan Misi Selesai'), findsNothing);
    },
  );

  testWidgets(
    'ExplorationMissionCard selesai menghilangkan redundansi ✓ dan (+XP) serta menampilkan tombol Bagikan Postingan',
    (tester) async {
      var shared = false;
      const mission = ExplorationMission(
        id: '42',
        title: 'Ekspedisi Penjelajah Kepulauan Raja Ampat (Wayag)',
        xpReward: 390,
        waypointCount: 1,
        durationMinutes: 45,
        difficulty: 'Sedang',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ExplorationMissionCard(
                mission: mission,
                isAtLocation: false,
                isCompleted: true,
                onSharePost: () => shared = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Misi Tuntas'), findsOneWidget);
      expect(find.text('+390 XP'), findsOneWidget);
      expect(find.textContaining('✓ Misi Tuntas'), findsNothing);
      expect(find.textContaining('(+390 XP)'), findsNothing);

      final shareBtn = find.byKey(
        const ValueKey('mission-card-share-post-button'),
      );
      expect(shareBtn, findsOneWidget);
      await tester.tap(shareBtn);
      await tester.pump();
      expect(shared, isTrue);
    },
  );
}
