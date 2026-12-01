import 'dart:convert';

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
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

/// In-memory Laravel /api/posts: create one post, create many posts, list
/// with the feed filters (search, following, author, destination), read one
/// and delete one. The store keeps Laravel's newest-first order.
///
/// Editing is intentionally not implemented: the Flutter client has no
/// PUT/PATCH /api/posts call, so there is nothing to exercise here (the
/// Laravel suite covers the edit contract).
class _FakeLaravelFeed {
  /// Every request the client sent, oldest first.
  final List<http.Request> requests = [];

  /// The posts the "server" holds, newest first.
  final List<Map<String, dynamic>> store = [];

  /// Ids the signed-in user (42) follows on the server.
  final Set<int> following = {15};

  /// Ids the API answers with 403 on DELETE (not the owner).
  final Set<int> refusedDeletes = {};

  int _nextId = 100;
  int totalXp = 3600;

  Map<String, dynamic> makePost(
    int id,
    int userId,
    String caption, {
    String location = 'Magelang',
    List<String> hashtags = const ['candi'],
    int destinationId = 7,
  }) => {
    'id': id,
    'user_id': userId,
    'user': {
      'id': userId,
      'name': userId == 42 ? 'Rakha Putra' : 'Ana Penjelajah',
      'username': userId == 42 ? 'rakha' : 'ana',
      'xp': 1200,
    },
    'destination_id': destinationId,
    'destination': {'id': destinationId, 'name': 'Borobudur'},
    'image_url': '/storage/posts/$id.jpg',
    'caption': caption,
    'location': location,
    'hashtags': hashtags,
    'likes_count': 2,
    'comments_count': 0,
    'is_liked': false,
    'is_saved': false,
    'created_at': '2026-10-22T03:00:00Z',
  };

  /// Seeds a post as the newest one, so seeding oldest-first mirrors the
  /// newest-first list Laravel returns.
  void seed(
    int id,
    int userId,
    String caption, {
    String location = 'Magelang',
    List<String> hashtags = const ['candi'],
    int destinationId = 7,
  }) {
    store.insert(
      0,
      makePost(
        id,
        userId,
        caption,
        location: location,
        hashtags: hashtags,
        destinationId: destinationId,
      ),
    );
  }

  /// GET /api/posts filters, following Laravel's PostController::customSearch.
  List<Map<String, dynamic>> _filtered(Map<String, String> query) {
    var result = List<Map<String, dynamic>>.of(store);
    final search = (query['search'] ?? '').trim();
    if (search.isNotEmpty) {
      final needle = search.replaceFirst('#', '').toLowerCase();
      result = result.where((post) {
        final user = post['user'] as Map<String, dynamic>;
        final haystack = [
          '${post['caption']}',
          '${post['location']}',
          (post['hashtags'] as List).join(' '),
          '${user['name']}',
        ].join(' ').toLowerCase();
        return haystack.contains(needle);
      }).toList();
    }
    if (query['following'] == '1') {
      result = result.where((post) => following.contains(post['user_id'])).toList();
    }
    final userId = query['user_id'] ?? '';
    if (userId.isNotEmpty) {
      result = result.where((post) => '${post['user_id']}' == userId).toList();
    }
    final destinationId = query['destination_id'] ?? '';
    if (destinationId.isNotEmpty) {
      result = result
          .where((post) => '${post['destination_id']}' == destinationId)
          .toList();
    }
    return result;
  }

  /// Reads one form field out of a raw multipart body.
  static String? _field(http.Request request, String name) {
    final body = latin1.decode(request.bodyBytes);
    final match = RegExp(
      'name="$name"\\r?\\n\\r?\\n([^\\r\\n]*)',
    ).firstMatch(body);
    return match?.group(1);
  }

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    final query = request.url.queryParameters;
    http.Response json(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

    if (path == '/api/posts' && request.method == 'GET') {
      final matched = _filtered(query);
      final perPage = int.tryParse(query['per_page'] ?? '') ?? 15;
      final page = int.tryParse(query['page'] ?? '') ?? 1;
      final from = (page - 1) * perPage;
      return json({
        'data': matched.skip(from).take(perPage).toList(),
        'total': matched.length,
        'per_page': perPage,
        'current_page': page,
        'last_page': matched.isEmpty ? 1 : ((matched.length - 1) ~/ perPage) + 1,
      });
    }

    if (path == '/api/posts' && request.method == 'POST') {
      final hashtags = <String>[];
      final body = latin1.decode(request.bodyBytes);
      final tagPattern = RegExp('name="hashtags\\[(\\d+)\\]"\\r?\\n\\r?\\n([^\\r\\n]*)');
      for (final match in tagPattern.allMatches(body)) {
        hashtags.add(match.group(2)!);
      }
      final id = _nextId++;
      final post = makePost(
        id,
        42,
        _field(request, 'caption') ?? '',
        location: _field(request, 'location') ?? 'Indonesia',
        hashtags: hashtags,
        destinationId: int.tryParse(_field(request, 'destination_id') ?? '') ?? 7,
      );
      store.insert(0, post);
      return json({'data': post, 'message': 'Created successfully.'}, 201);
    }

    final single = RegExp(r'^/api/posts/(\d+)$').firstMatch(path);
    if (single != null) {
      final id = int.parse(single.group(1)!);
      final index = store.indexWhere((post) => post['id'] == id);
      if (request.method == 'DELETE') {
        if (refusedDeletes.contains(id)) {
          return json({
            'status': 403,
            'error': 'You may only delete your own posts.',
          }, 403);
        }
        if (index == -1) return json({'status': 404, 'error': 'Not found'}, 404);
        store.removeAt(index);
        return json({'data': null, 'message': 'Deleted successfully.'});
      }
      if (request.method == 'GET') {
        if (index == -1) return json({'status': 404, 'error': 'Not found'}, 404);
        return json({'data': store[index]});
      }
    }

    if (path == '/api/stories') return json({'data': []});
    if (path == '/api/gamification/progress') {
      return json({
        'data': {'total_xp': totalXp, 'weekly_xp': 200},
      });
    }
    if (path == '/api/users/42/following') {
      return json({
        'data': [
          for (final id in following)
            {
              'id': '$id',
              'name': 'Ana Penjelajah',
              'handle': '@ana',
              'level': 5,
              'avatar_path': 'assets/images/profiluser.png',
              'visited_spots_count': 4,
              'is_following': true,
              'is_follower': false,
              'bio': 'Suka candi',
            },
        ],
      });
    }
    if (path == '/api/feeds/discovery') {
      return json({
        'data': {
          'popular_hashtags': ['#bromo'],
          'recommended_travelers': <Object>[],
        },
      });
    }
    if (path == '/api/search/users') return json({'data': [], 'total': 0});
    if (path.endsWith('/like') || path.endsWith('/save')) {
      return json({'data': {}});
    }
    return json({'message': 'not found'}, 404);
  });
}

FeedsApiService _serviceFor(_FakeLaravelFeed feed) =>
    FeedsApiService(ApiClient(client: feed.client, baseUrl: 'http://fake.local'));

Future<(ProviderContainer, _FakeLaravelFeed)> _signedIn() async {
  SharedPreferences.setMockInitialValues({});
  final feed = _FakeLaravelFeed();
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(client: feed.client, baseUrl: 'http://fake.local'),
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
  return (container, feed);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('create one post', () {
    test(
      'the API service sends a multipart POST /api/posts with every feed field',
      () async {
        final feed = _FakeLaravelFeed();
        final service = _serviceFor(feed);

        final response = await service.createPost(
          caption: 'Sunrise di Bromo',
          location: 'Bromo, Jawa Timur',
          hashtags: const ['bromo', 'sunrise'],
          missionId: 4,
          imageBytes: const [1, 2, 3],
          imageFileName: 'bromo.jpg',
        );

        final upload = feed.requests.singleWhere((r) => r.method == 'POST');
        expect(upload.url.path, '/api/posts');
        final body = latin1.decode(upload.bodyBytes);
        expect(body, contains('Sunrise di Bromo'));
        expect(body, contains('Bromo, Jawa Timur'));
        expect(body, contains('name="hashtags[0]"'));
        expect(body, contains('name="hashtags[1]"'));
        expect(body, contains('name="mission_id"'));
        expect(body, contains('bromo.jpg'));
        // The author comes from the bearer token, never from a form field.
        expect(body, isNot(contains('name="user_id"')));

        expect(response['data']['id'], 100);
        expect(feed.store, hasLength(1));
      },
    );

    test('the repository caches the created post and the server keeps it', () async {
      final feed = _FakeLaravelFeed();
      feed.seed(7, 15, 'Punya Ana');
      final repository = FeedsRemoteRepository(_serviceFor(feed));

      await repository.fetchPosts();
      expect(repository.getPosts().map((p) => p.id), ['7']);

      final created = await repository.createPost(
        caption: 'Liburan ke Yogyakarta',
        location: 'Yogyakarta',
        hashtags: const ['#jogja'],
        imageBytes: const [9, 9, 9],
        imageFileName: 'jogja.jpg',
      );

      expect(created.id, '100');
      expect(created.caption, 'Liburan ke Yogyakarta');
      expect(created.hashtags, ['#jogja']);
      expect(created.location, 'Yogyakarta');
      expect(repository.getPosts().map((p) => p.id), ['100', '7']);
      expect(feed.store.first['caption'], 'Liburan ke Yogyakarta');

      final detail = await repository.fetchPostById('100');
      expect(detail.caption, 'Liburan ke Yogyakarta');

      final refreshed = await repository.fetchPosts();
      expect(refreshed.map((p) => p.id), ['100', '7']);
    });

    test('publishing one post puts it on the server and at the top of the feed', () async {
      final (container, feed) = await _signedIn();
      feed.seed(7, 15, 'Punya Ana');
      final feeds = container.read(feedsViewModelProvider.notifier);
      await feeds.refreshFromServer();

      final result = await feeds.publishPost(
        caption: 'Sunrise di Bromo',
        location: 'Bromo, Jawa Timur',
        imagePath: 'assets/images/destination_borobudur.png',
        hashtags: const ['#bromo'],
      );

      expect(result.isSuccess, isTrue);
      expect(feed.store, hasLength(2));
      expect(feed.store.first['caption'], 'Sunrise di Bromo');

      final state = container.read(feedsViewModelProvider);
      expect(state.posts.map((p) => p.id), ['100', '7']);
      expect(state.posts.first.caption, 'Sunrise di Bromo');
      expect(state.posts.first.authorId, 'kamu');
    });
  });

  group('create many posts', () {
    test('every post reaches the server newest-first and survives a refresh', () async {
      final feed = _FakeLaravelFeed();
      final repository = FeedsRemoteRepository(_serviceFor(feed));

      for (var index = 1; index <= 5; index++) {
        final created = await repository.createPost(
          caption: 'Post ke-$index',
          location: 'Magelang',
          hashtags: const ['#trip'],
          imageBytes: const [1],
          imageFileName: 'post-$index.jpg',
        );
        expect(created.caption, 'Post ke-$index');
      }

      final expected = [
        'Post ke-5',
        'Post ke-4',
        'Post ke-3',
        'Post ke-2',
        'Post ke-1',
      ];
      expect(feed.store, hasLength(5));
      expect(feed.store.map((p) => p['caption']).toList(), expected);
      expect(
        feed.store.map((p) => p['id']).toList(),
        [104, 103, 102, 101, 100],
      );

      final refreshed = await repository.fetchPosts();
      expect(refreshed.map((p) => p.caption).toList(), expected);
      expect(repository.getPosts().map((p) => p.caption).toList(), expected);
    });

    test('publishing many posts keeps the feed newest-first after a refresh', () async {
      final (container, feed) = await _signedIn();
      feed.seed(7, 15, 'Punya Ana');
      final feeds = container.read(feedsViewModelProvider.notifier);
      await feeds.refreshFromServer();

      for (var index = 1; index <= 5; index++) {
        final result = await feeds.publishPost(
          caption: 'Post ke-$index',
          location: 'Magelang',
          imagePath: 'assets/images/destination_borobudur.png',
        );
        expect(result.isSuccess, isTrue, reason: 'post ke-$index publish');
      }

      final expected = [
        'Post ke-5',
        'Post ke-4',
        'Post ke-3',
        'Post ke-2',
        'Post ke-1',
        'Punya Ana',
      ];
      expect(feed.store, hasLength(6));
      expect(
        container.read(feedsViewModelProvider).posts.map((p) => p.caption).toList(),
        expected,
      );

      await feeds.refreshPosts();
      expect(
        container.read(feedsViewModelProvider).posts.map((p) => p.caption).toList(),
        expected,
      );
    });
  });

  group('delete one post', () {
    test('the repository drops it from the server and from the feed cache', () async {
      final feed = _FakeLaravelFeed();
      feed.seed(7, 15, 'Ana satu');
      feed.seed(8, 42, 'Milikku');
      feed.seed(9, 15, 'Ana dua');
      final repository = FeedsRemoteRepository(_serviceFor(feed));

      await repository.fetchPosts();
      expect(repository.getPosts().map((p) => p.id), ['9', '8', '7']);

      final deleted = await repository.deletePost('8');
      expect(deleted, isTrue);
      expect(feed.store.map((p) => p['id']), [9, 7]);
      expect(repository.getPosts().map((p) => p.id), ['9', '7']);

      final refreshed = await repository.fetchPosts();
      expect(refreshed.map((p) => p.id), ['9', '7']);
    });

    test('a delete the API refuses with 403 keeps the post', () async {
      final feed = _FakeLaravelFeed();
      feed.seed(7, 15, 'Milik Ana');
      feed.refusedDeletes.add(7);
      final repository = FeedsRemoteRepository(_serviceFor(feed));
      await repository.fetchPosts();

      await expectLater(
        repository.deletePost('7'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            403,
          ),
        ),
      );
      expect(feed.store.map((p) => p['id']), [7]);
      expect(repository.getPosts().map((p) => p.id), ['7']);
    });

    test('the view model clears the feed, following tab and search results', () async {
      final (container, feed) = await _signedIn();
      feed.seed(7, 15, 'Sunrise di Bromo');
      feed.seed(8, 16, 'Candi lain');
      final feeds = container.read(feedsViewModelProvider.notifier);
      await feeds.refreshFromServer();

      feeds.setFollowingOnly(true);
      await feeds.loadFollowingPosts();
      await feeds.searchOnServer('bromo');

      var state = container.read(feedsViewModelProvider);
      expect(state.followingPosts!.map((p) => p.id), ['7']);
      expect(state.serverSearchPosts.map((p) => p.id), ['7']);
      expect(feeds.visiblePosts.map((p) => p.id), ['7']);

      expect(await feeds.deletePost('7'), isTrue);

      state = container.read(feedsViewModelProvider);
      expect(state.posts.map((p) => p.id), ['8']);
      expect(state.followingPosts!.map((p) => p.id), isEmpty);
      expect(state.serverSearchPosts.map((p) => p.id), isEmpty);
      expect(feeds.visiblePosts, isEmpty);
      expect(feed.store.map((p) => p['id']), [8]);
    });

    test('a delete the server refuses keeps the post in the feed', () async {
      final (container, feed) = await _signedIn();
      feed.seed(7, 15, 'Milik Ana');
      feed.refusedDeletes.add(7);
      final feeds = container.read(feedsViewModelProvider.notifier);
      await feeds.refreshFromServer();

      expect(await feeds.deletePost('7'), isFalse);
      expect(
        container.read(feedsViewModelProvider).posts.map((p) => p.id),
        contains('7'),
      );
      expect(feed.store.map((p) => p['id']), [7]);
    });
  });

  group('filter the feed', () {
    test('every filter sends its query and never replaces the For You cache', () async {
      final feed = _FakeLaravelFeed();
      feed.seed(7, 15, 'Sunrise di Bromo', location: 'Bromo');
      feed.seed(8, 42, 'Pantai pink', location: 'Labuan Bajo', destinationId: 9);
      feed.seed(9, 16, 'Candi cantik');
      final repository = FeedsRemoteRepository(_serviceFor(feed));

      await repository.fetchPosts();
      final mainCache = repository.getPosts().map((p) => p.id).toList();
      expect(mainCache, ['9', '8', '7']);

      expect((await repository.fetchPosts(search: 'bromo')).map((p) => p.id), ['7']);
      expect((await repository.fetchPosts(userId: '15')).map((p) => p.id), ['7']);
      expect(
        (await repository.fetchPosts(destinationId: '9')).map((p) => p.id),
        ['8'],
      );
      expect(
        (await repository.fetchPosts(following: true)).map((p) => p.id),
        ['7'],
      );

      expect(
        repository.getPosts().map((p) => p.id).toList(),
        mainCache,
        reason: 'a filtered fetch must not replace the For You feed',
      );

      final queries = feed.requests
          .where((r) => r.method == 'GET' && r.url.path == '/api/posts')
          .map((r) => r.url.queryParameters)
          .toList();
      expect(
        queries.any(
          (q) =>
              q['search'] == 'bromo' &&
              q['page'] == '1' &&
              q['per_page'] == '15',
        ),
        isTrue,
      );
      expect(queries.any((q) => q['user_id'] == '15'), isTrue);
      expect(queries.any((q) => q['destination_id'] == '9'), isTrue);
      expect(queries.any((q) => q['following'] == '1'), isTrue);
    });

    test('the Following tab only shows posts of followed travelers', () async {
      final (container, feed) = await _signedIn();
      feed.seed(7, 15, 'Dari yang diikuti');
      feed.seed(8, 16, 'Dari orang asing');
      feed.seed(9, 42, 'Punyaku');
      final feeds = container.read(feedsViewModelProvider.notifier);
      await feeds.refreshFromServer();
      expect(feeds.visiblePosts.map((p) => p.id), ['9', '8', '7']);

      feeds.setFollowingOnly(true);
      await feeds.loadFollowingPosts();

      final state = container.read(feedsViewModelProvider);
      expect(state.followingPosts!.map((p) => p.id), ['7']);
      expect(feeds.visiblePosts.map((p) => p.id), ['7']);
      expect(
        feed.requests.any(
          (r) =>
              r.url.path == '/api/posts' &&
              r.url.queryParameters['following'] == '1',
        ),
        isTrue,
      );
    });

    test('the server search narrows the feed to the matching posts', () async {
      final (container, feed) = await _signedIn();
      feed.seed(7, 15, 'Sunrise di Bromo');
      feed.seed(8, 16, 'Candi cantik');
      final feeds = container.read(feedsViewModelProvider.notifier);
      await feeds.refreshFromServer();

      await feeds.searchOnServer('bromo');

      final state = container.read(feedsViewModelProvider);
      expect(state.serverSearchQuery, 'bromo');
      expect(state.serverSearchPosts.map((p) => p.id), ['7']);
      expect(feeds.searchPosts('bromo').map((p) => p.id), contains('7'));
      expect(
        feed.requests.any(
          (r) =>
              r.url.path == '/api/posts' &&
              r.url.queryParameters['search'] == 'bromo',
        ),
        isTrue,
      );
    });

    test('the author filter loads only that author posts', () async {
      final (container, feed) = await _signedIn();
      feed.seed(7, 15, 'Punya Ana');
      feed.seed(8, 16, 'Punya Budi');
      final feeds = container.read(feedsViewModelProvider.notifier);
      await feeds.refreshFromServer();

      await feeds.loadAuthorPosts('15');

      expect(feeds.postsByAuthor('15').map((p) => p.id), ['7']);
      expect(
        feed.requests.any(
          (r) =>
              r.url.path == '/api/posts' &&
              r.url.queryParameters['user_id'] == '15',
        ),
        isTrue,
      );
    });
  });
}
