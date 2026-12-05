import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/views/feed_other_user_profile_view.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

/// Fake Laravel for the social feed: posts with filters, follow toggles,
/// follow lists, user search, discovery and a public profile.
class _FakeServer {
  final List<http.Request> requests = [];

  /// Ids the signed-in user (42) follows on the server.
  final Set<int> following = {15};

  /// Follow toggles for these ids fail with a server error.
  final Set<int> failingFollows = {};

  /// Search answers wait on these gates, to make responses finish out of
  /// order in tests.
  final Map<String, Completer<void>> searchGates = {};

  Map<String, dynamic> _post(int id, int userId, String caption) => {
    'id': id,
    'user_id': userId,
    'user': {'id': userId, 'name': 'User $userId', 'xp': 1200},
    'image_url': '/storage/posts/$id.jpg',
    'caption': caption,
    'location': 'Magelang',
    'hashtags': ['candi'],
    'likes_count': 2,
    'comments_count': 0,
    'is_liked': id == 21,
    'is_saved': false,
    'created_at': '2026-10-22T03:00:00Z',
  };

  Map<String, dynamic> _row(int id, String name) => {
    'id': '$id',
    'name': name,
    'handle': '@${name.toLowerCase().replaceAll(' ', '')}',
    'level': 5,
    'avatar_path': 'assets/images/profiluser.png',
    'visited_spots_count': 2,
    'is_following': following.contains(id),
    'is_follower': id == 16,
    'bio': 'Bio $name',
  };

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    final query = request.url.queryParameters;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (path == '/api/posts' && request.method == 'GET') {
      if (query['following'] == '1') {
        return json({
          'data': [_post(21, 15, 'Dari yang diikuti')],
        });
      }
      if ((query['search'] ?? '').isNotEmpty) {
        final gate = searchGates[query['search']];
        if (gate != null) await gate.future;
        return json({
          'data': [_post(31, 16, 'Sunrise di Bromo')],
        });
      }
      if (query['user_id'] == '15') {
        return json({
          'data': [_post(7, 15, 'Punya 15'), _post(21, 15, 'Lagi 15')],
        });
      }
      return json({
        'data': [_post(7, 15, 'Punya 15'), _post(8, 42, 'Punyaku')],
      });
    }
    if (path == '/api/stories') return json({'data': []});
    if (path == '/api/users/42/following') {
      return json({
        'data': [for (final id in following) _row(id, 'User $id')],
      });
    }
    if (path == '/api/users/42/followers') {
      return json({
        'data': [_row(16, 'Budi Santoso')],
      });
    }
    final follow = RegExp(r'^/api/users/(\d+)/follow$').firstMatch(path);
    if (follow != null && request.method == 'POST') {
      final id = int.parse(follow.group(1)!);
      if (failingFollows.contains(id)) {
        return json({'status': 500, 'error': 'Server error'}, 500);
      }
      if (!following.remove(id)) following.add(id);
      return json({
        'data': {
          'is_following': following.contains(id),
          'target_user_id': '$id',
          'followers_count': following.contains(id) ? 4 : 3,
        },
      });
    }
    if (path == '/api/search/users') {
      return json({
        'data': [_row(16, 'Budi Bromo')],
        'total': 1,
      });
    }
    if (path == '/api/feeds/discovery') {
      return json({
        'data': {
          'popular_hashtags': ['#KawahIjen', 'Bromo'],
          'recommended_travelers': [
            {
              'id': '17',
              'name': 'Top Explorer',
              'handle': '@topexplorer',
              'level': 'Lvl 12',
              'avatar_path': 'assets/images/profiluser.png',
              'is_following': false,
            },
          ],
        },
      });
    }
    if (path == '/api/users/15/profile') {
      return json({
        'data': {
          'id': '15',
          'name': 'Ana Putri',
          'handle': '@anaputri',
          'level': 'Lvl 3',
          'level_title': 'Level 3 Wanderer',
          'rank_badge': 'Penjelajah Pemula',
          'bio': 'Suka candi',
          'avatar_path': 'assets/images/profiluser.png',
          'cover_path': 'assets/images/backgrounduser.png',
          'destinations_count': 4,
          'followers_count': 12,
          'following_count': 8,
          'posts_count': 2,
          'distance_km': 42.5,
          'is_following': true,
          'is_follower': false,
          'photos': [
            {
              'id': '7',
              'title': 'Punya 15',
              'location': 'Candi Pawon',
              'date': '22 Oct 2026',
              'likes_count': 2,
              'image_path': 'http://fake.local/storage/posts/7.jpg',
              'caption': 'Punya 15',
              'is_liked_by_user': false,
            },
          ],
          'badges': [
            {
              'id': '3',
              'title': 'Pendaki Puncak',
              'icon_key': 'mountain',
              'category': 'mountain_peak',
            },
          ],
        },
      });
    }
    if (path.endsWith('/like') || path.endsWith('/save')) {
      return json({'data': {}});
    }
    return json({'message': 'not found'}, 404);
  });

  bool requested(String method, String path) =>
      requests.any((r) => r.method == method && r.url.path == path);
}

Future<(ProviderContainer, _FakeServer)> _signedIn() async {
  SharedPreferences.setMockInitialValues({});
  final server = _FakeServer();
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: server.client, baseUrl: 'http://fake.local'),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(sessionProvider.future);
  await container
      .read(sessionProvider.notifier)
      .signIn(FakeAuthRepository.resultFor('user@viaja.com'));
  container.read(feedsViewModelProvider);
  container.read(profileViewModelProvider);
  return (container, server);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signed in, following ids and discovery come from the server', () async {
    final (container, _) = await _signedIn();
    await container.read(feedsViewModelProvider.notifier).refreshFromServer();

    final state = container.read(feedsViewModelProvider);
    // The sample 'rakhuy' follow is replaced by the server list.
    expect(state.followedTravelerIds, {'15'});
    expect(state.popularHashtags, ['#KawahIjen', '#Bromo']);
    expect(state.recommendedTravelers.map((t) => t.id), ['17']);
  });

  test('toggleFollow calls the server and updates the profile lists', () async {
    final (container, server) = await _signedIn();
    final feeds = container.read(feedsViewModelProvider.notifier);
    await feeds.refreshFromServer();
    await container.read(profileViewModelProvider.notifier).loadFollowLists();
    expect(
      container.read(profileViewModelProvider).following.map((u) => u.id),
      ['15'],
    );

    await feeds.toggleFollow('16');

    expect(server.requested('POST', '/api/users/16/follow'), isTrue);
    expect(container.read(feedsViewModelProvider).followedTravelerIds, {
      '15',
      '16',
    });
    final profile = container.read(profileViewModelProvider);
    expect(profile.following.map((u) => u.id), containsAll(['15', '16']));
    expect(
      profile.followers.singleWhere((u) => u.id == '16').isFollowing,
      isTrue,
    );

    // Sample travelers stay local: no server call.
    await feeds.toggleFollow('bahrul');
    expect(server.requested('POST', '/api/users/bahrul/follow'), isFalse);
    expect(
      container.read(feedsViewModelProvider).followedTravelerIds,
      contains('bahrul'),
    );
  });

  test('a failed follow request is rolled back', () async {
    final (container, server) = await _signedIn();
    server.failingFollows.add(99);
    final feeds = container.read(feedsViewModelProvider.notifier);

    await feeds.toggleFollow('99');

    expect(server.requested('POST', '/api/users/99/follow'), isTrue);
    expect(
      container.read(feedsViewModelProvider).followedTravelerIds,
      isNot(contains('99')),
    );
  });

  test('profile follow toggle goes through the server follow', () async {
    final (container, server) = await _signedIn();
    final profileVm = container.read(profileViewModelProvider.notifier);
    await profileVm.loadFollowLists();
    expect(
      container.read(profileViewModelProvider).followers.map((u) => u.id),
      ['16'],
    );

    profileVm.toggleFollow('16');
    await pumpEventQueue();

    expect(server.requested('POST', '/api/users/16/follow'), isTrue);
    expect(
      container.read(profileViewModelProvider).following.map((u) => u.id),
      contains('16'),
    );
    expect(
      container.read(feedsViewModelProvider).followedTravelerIds,
      contains('16'),
    );
  });

  test('the Following tab loads posts?following=1 from the server', () async {
    final (container, server) = await _signedIn();
    final feeds = container.read(feedsViewModelProvider.notifier);
    await feeds.refreshFromServer();

    feeds.setFollowingOnly(true);
    await feeds.loadFollowingPosts();

    expect(
      server.requests.any(
        (r) =>
            r.url.path == '/api/posts' &&
            r.url.queryParameters['following'] == '1',
      ),
      isTrue,
    );
    expect(feeds.visiblePosts.map((p) => p.id), ['21']);
    expect(container.read(feedsViewModelProvider).likedPostIds, contains('21'));
    // The main feed is untouched.
    expect(container.read(feedsViewModelProvider).posts.map((p) => p.id), [
      '7',
      '8',
    ]);
  });

  test('search merges server posts and travelers with local results', () async {
    final (container, server) = await _signedIn();
    final feeds = container.read(feedsViewModelProvider.notifier);

    feeds.setSearchQuery('bromo');
    await feeds.searchOnServer('bromo');

    expect(
      server.requests.any(
        (r) =>
            r.url.path == '/api/posts' &&
            r.url.queryParameters['search'] == 'bromo',
      ),
      isTrue,
    );
    expect(
      server.requests.any(
        (r) =>
            r.url.path == '/api/search/users' &&
            r.url.queryParameters['keyword'] == 'bromo',
      ),
      isTrue,
    );
    expect(feeds.searchPosts('bromo').map((p) => p.id), contains('31'));
    expect(feeds.searchTravelers('bromo').map((t) => t.id), contains('16'));

    feeds.clearSearchQuery();
    expect(feeds.searchPosts('bromo').map((p) => p.id), isNot(contains('31')));
  });

  test(
    'a slower answer for an older query cannot overwrite newer results',
    () async {
      final (container, server) = await _signedIn();
      final feeds = container.read(feedsViewModelProvider.notifier);
      final gate = Completer<void>();
      server.searchGates['bromo'] = gate;

      final older = feeds.searchOnServer('bromo');
      await Future<void>.delayed(Duration.zero);
      await feeds.searchOnServer('candi');
      expect(container.read(feedsViewModelProvider).serverSearchQuery, 'candi');

      gate.complete();
      await older;
      expect(container.read(feedsViewModelProvider).serverSearchQuery, 'candi');
    },
  );

  test('another explorer profile loads from the server', () async {
    final (container, _) = await _signedIn();

    final profile = await container.read(
      feedTravelerProfileProvider('15').future,
    );
    await pumpEventQueue();

    expect(profile.name, 'Ana Putri');
    expect(profile.viewerFollows, isTrue);
    expect(profile.postsCount, 2);
    expect(profile.badges.single.iconKey, 'mountain');
    expect(
      profile.photos.single.imagePath,
      'http://fake.local/storage/posts/7.jpg',
    );
    final feeds = container.read(feedsViewModelProvider.notifier);
    expect(
      container.read(feedsViewModelProvider).followedTravelerIds,
      contains('15'),
    );
    // The posts section uses posts?user_id=15, not only the loaded feed.
    expect(feeds.postsByAuthor('15').map((p) => p.id), ['7', '21']);
  });

  testWidgets('the explorer profile page shows a server traveler', (
    tester,
  ) async {
    late ProviderContainer container;
    await tester.runAsync(() async {
      (container, _) = await _signedIn();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: FeedOtherUserProfileView(userId: '15')),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('Pengguna tidak ditemukan'), findsNothing);
    expect(find.text('Ana Putri'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await tester.pump();
  });

  test('a per-author fetch does not replace the main feed cache', () async {
    final server = _FakeServer();
    final repository = FeedsRemoteRepository(
      FeedsApiService(
        ApiClient(client: server.client, baseUrl: 'http://fake.local'),
      ),
    );

    await repository.fetchPosts();
    expect(repository.getPosts().map((p) => p.id), ['7', '8']);

    await repository.fetchPosts(userId: '15');
    await repository.fetchPosts(following: true);
    await repository.fetchPosts(search: 'bromo');

    expect(repository.getPosts().map((p) => p.id), ['7', '8']);
    expect(repository.likedPostIds, isEmpty);
  });
}
