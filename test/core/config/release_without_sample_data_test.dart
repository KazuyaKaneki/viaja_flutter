import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/event/presentation/view_models/event_view_model.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_repository.dart';
import 'package:viaja_app/features/home/data/repositories/mission_repository.dart';
import 'package:viaja_app/features/home/domain/models/event_hero_variant.dart';
import 'package:viaja_app/features/home/presentation/view_models/notification_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';
import 'package:viaja_app/features/home/presentation/widgets/event_hero/event_hero_card.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_repository.dart';
import 'package:viaja_app/features/league/presentation/view_models/league_view_model.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_repository.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';

/// Release builds turn sample content off: nothing invented may show while
/// the server has no data yet.
void main() {
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    SampleData.enabled = false;
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
    SampleData.reset();
  });

  test('feed has no sample people, posts or stories', () {
    final feed = defaultFeedsRepository();
    expect(feed, isA<EmptyFeedsRepository>());
    expect(feed.getPosts(), isEmpty);
    expect(feed.getUsers(), isEmpty);
    expect(feed.getStories(), isEmpty);
    expect(feed.getNotifications(), isEmpty);
  });

  test('profile starts blank and never borrows the sample photo', () {
    final repository = ProfileRepository();
    final profile = repository.getUserProfile();
    expect(profile.name, isEmpty);
    expect(profile.followersCount, 0);
    expect(profile.avatarPath, UserProfile.neutralAvatarPath);
    expect(repository.getPhotos(), isEmpty);
    expect(repository.getFollowers(), isEmpty);
    expect(repository.getBadges(), isEmpty);
    expect(repository.getVisitedDestinations(), isEmpty);

    repository.applyRemoteProfile(
      RemoteProfile.fromJson(const {
        'id': 7,
        'name': 'Raka',
        'email': 'raka@example.com',
      }),
    );
    expect(repository.getUserProfile().name, 'Raka');
    expect(
      repository.getUserProfile().avatarPath,
      UserProfile.neutralAvatarPath,
    );
  });

  test('catalogue ratings are hidden until the server sends reviews', () {
    const sample = CatalogDestination(
      id: 'dest-1',
      name: 'Destinasi',
      location: 'Lokasi',
      category: '',
      latitude: 0,
      longitude: 0,
      rating: 4.8,
      reviewCount: 120,
      xpReward: 100,
      openingHours: '-',
      ticketPrice: '-',
      imagePath: '',
    );
    expect(sample.rating, 0);
    expect(sample.reviewCount, 0);

    final reviewed = sample.copyWith(
      rating: 4.5,
      reviewCount: 2,
    );
    expect(reviewed.rating, 4.5);
    expect(reviewed.reviewCount, 2);
  });

  test('no sample history, journey, streak, missions or reviews', () async {
    expect(
      container.read(missionHistoryRepositoryProvider).getCompletedMissions(),
      isEmpty,
    );
    final journey = container.read(journeyRepositoryProvider).getJourney();
    expect(journey.recordedCheckIns, 0);
    expect(journey.monthlyDistanceKm, 0);
    final streak = container
        .read(streakRepositoryProvider)
        .getStreak(today: DateTime(2026, 10, 24));
    expect(streak.currentStreak, 0);
    expect(streak.activeDays, isEmpty);
    final missions = container.read(missionRepositoryProvider);
    expect(await missions.getDailyMissions(), isEmpty);
    expect(await missions.getRegions(), isEmpty);
    expect(SearchRepository().getReviews(), isEmpty);
    expect(
      container
          .read(explorationRepositoryProvider)
          .getMissionWaypoints('mgl-borobudur-challenge'),
      isEmpty,
    );
  });

  test('a fresh account starts at 0 XP with no sample notifications', () {
    expect(container.read(userProgressProvider).totalXp, 0);
    expect(container.read(notificationViewModelProvider).items, isEmpty);
  });

  test('league shows only the user until the server league loads', () {
    final standings = container.read(leagueViewModelProvider).standings;
    expect(standings, hasLength(1));
    expect(standings.single.isCurrentUser, isTrue);
  });

  test('without a running event there is no event or leaderboard', () {
    final state = container.read(eventViewModelProvider);
    expect(state.hasEvent, isFalse);
    expect(state.locations, isEmpty);
    expect(state.leaderboard, isEmpty);
  });

  testWidgets('the Home event card is hidden without a running event', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: EventHeroCard(placement: EventHeroPlacement.home),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Lanjutkan Event'), findsNothing);
    expect(find.byType(EventHeroCard), findsOneWidget);
  });
}
