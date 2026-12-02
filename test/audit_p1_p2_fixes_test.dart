import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/home/data/repositories/notification_remote_repository.dart';
import 'package:viaja_app/features/home/domain/models/home_arrival.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_arrival_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/home_check_in_card.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/widgets/follower_avatar.dart';
import 'package:viaja_app/features/search/data/repositories/destination_review_remote_repository.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';

class _EmptyHomeArrivalNotifier extends HomeArrivalViewModel {
  @override
  HomeArrival build() => HomeArrival.empty();
}

void main() {
  group('P1 & P2 CRUD and general fallback fixes', () {
    test('UserSession.signedOut clears userName and userEmail', () {
      const signedIn = UserSession(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        hasCompletedPermissions: true,
        userName: 'Budi',
        userEmail: 'budi@viaja.com',
        userId: '7',
        userRole: 'user',
        accessToken: 'tok',
      );
      final out = signedIn.signedOut();
      expect(out.isLoggedIn, isFalse);
      expect(out.userName, isNull);
      expect(out.userEmail, isNull);
      expect(out.userId, isNull);
    });

    test('General model defaults do not use specific demo strings', () {
      const review = DestinationReview(
        destinationId: 'd-1',
        author: 'Rina',
        avatarPath: '',
        dateLabel: 'Baru saja',
        rating: 5,
        message: 'Bagus',
      );
      expect(review.authorLevel, '');

      const badge = ProfileBadge(
        id: 'b-1',
        name: 'Badge Uji',
        subtitle: 'Sub',
        location: '',
        description: 'Desc',
        category: BadgeCategory.unesco,
        xpReward: 100,
        isUnlocked: false,
      );
      expect(badge.completionDate, '');
      expect(badge.collectorsCount, 0);
      expect(badge.collectorsRatio, 0.0);
      expect(badge.collectorInitials, isEmpty);

      const quest = QuestItem(
        id: 'q-1',
        title: 'Quest Uji',
        subtitle: 'Sub',
        xpReward: 50,
        currentProgress: 0,
        maxProgress: 1,
        durationMinutes: 10,
        waypointCount: 1,
        difficulty: MissionDifficulty.easy,
      );
      expect(quest.regionId, '');
    });

    testWidgets(
      'HomeCheckInCard with HomeArrival.empty renders SizedBox.shrink',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              homeArrivalViewModelProvider.overrideWith(
                _EmptyHomeArrivalNotifier.new,
              ),
            ],
            child: const MaterialApp(
              home: Scaffold(body: HomeCheckInCard()),
            ),
          ),
        );
        expect(find.byType(HomeNavigatingCard), findsNothing);
      },
    );

    testWidgets(
      'FollowerAvatar safely handles network URL without AssetImage error',
      (tester) async {
        const follower = FollowerUser(
          id: 'u-2',
          name: 'Andi Pratama',
          handle: '@andi',
          level: 2,
          avatarPath: 'https://example.com/avatar.jpg',
          visitedSpotsCount: 3,
          isFollowing: false,
          isFollower: true,
        );
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(body: FollowerAvatar(user: follower, size: 40)),
          ),
        );
        expect(find.byType(FollowerAvatar), findsOneWidget);
      },
    );

    test(
      'FeedsRemoteRepository uses general fallbacks and calls share/comment/block APIs',
      () async {
        final called = <String>[];
        final mockClient = MockClient((request) async {
          called.add('${request.method} ${request.url.path}');
          if (request.url.path == ApiConstants.posts) {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 5,
                    'caption': 'Post tanpa lokasi & user',
                    'image_url': '',
                  },
                ],
              }),
              200,
            );
          }
          if (request.url.path == ApiConstants.postShare('5')) {
            return http.Response(
              jsonEncode({
                'data': {'post_id': '5', 'shares_count': 3},
              }),
              200,
            );
          }
          return http.Response(jsonEncode({'data': {}}), 200);
        });

        final client = ApiClient(
          client: mockClient,
          baseUrl: 'http://fake.local',
          authToken: 'tok',
        );
        final repo = FeedsRemoteRepository(FeedsApiService(client));

        final page = await repo.fetchPostPage();
        expect(page.posts.single.authorId, '');
        expect(page.posts.single.location, '');

        final shares = await repo.sharePost('5');
        expect(shares, 3);
        await repo.deleteComment('9');
        await repo.blockUser('12');

        expect(called, contains('POST /api/posts/5/share'));
        expect(called, contains('DELETE /api/comments/9'));
        expect(called, contains('POST /api/users/12/block'));
      },
    );

    test(
      'DestinationReviewRemoteRepository & NotificationRemoteRepository call DELETE endpoints',
      () async {
        final called = <String>[];
        final mockClient = MockClient((request) async {
          called.add('${request.method} ${request.url.path}');
          return http.Response(jsonEncode({'data': {}}), 200);
        });
        final client = ApiClient(
          client: mockClient,
          baseUrl: 'http://fake.local',
          authToken: 'tok',
        );

        await DestinationReviewRemoteRepository(
          client,
        ).deleteReview(serverDestinationId: 10, reviewId: '25');
        await NotificationRemoteRepository(client).deleteNotification('n-8');

        expect(called, contains('DELETE /api/destinations/10/reviews/25'));
        expect(called, contains('DELETE /api/me/notifications/n-8'));
      },
    );
  });
}
