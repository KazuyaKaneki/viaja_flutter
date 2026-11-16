import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/feeds/presentation/view_models/feeds_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/user_progress_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

/// Fake Laravel: a post list, post/story uploads, and progress whose total
/// grows by the XP the server would award.
class _FakeServer {
  int totalXp = 3600;
  final List<http.BaseRequest> requests = [];
  List<Map<String, dynamic>> stories = [];
  List<String> createdPostImages = [];

  Map<String, dynamic> _post(int id, int userId, String caption) => {
    'id': id,
    'user_id': userId,
    'user': {'id': userId, 'name': userId == 42 ? 'Viaja Explorer' : 'Ana'},
    'image_url': '/storage/posts/$id.jpg',
    'caption': caption,
    'location': 'Magelang',
    'hashtags': ['candi'],
    'likes_count': 3,
    'comments_count': 0,
    'is_liked': id == 7,
    'is_saved': false,
    'created_at': '2026-10-22T03:00:00Z',
  };

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response json(Object body, [int status = 200]) =>
        http.Response(jsonEncode(body), status);

    if (path == '/api/posts' && request.method == 'GET') {
      return json({
        'data': [_post(7, 15, 'Punya Ana'), _post(8, 42, 'Punyaku')],
        'last_page': 1,
      });
    }
    if (path == '/api/posts' && request.method == 'POST') {
      totalXp += 150;
      final post = _post(9, 42, 'Baru');
      if (createdPostImages.isNotEmpty) {
        post['image_url'] = createdPostImages.first;
        post['images'] = createdPostImages;
      }
      return json({'data': post, 'message': 'ok'}, 201);
    }
    if (path == '/api/stories' && request.method == 'GET') {
      return json({'data': stories});
    }
    if (RegExp(r'^/api/stories/\d+/view$').hasMatch(path) &&
        request.method == 'POST') {
      return json({'data': {}});
    }
    if (path == '/api/stories' && request.method == 'POST') {
      totalXp += 50;
      return json({
        'data': {'id': 3},
        'message': 'ok',
      }, 201);
    }
    if (path == '/api/gamification/progress') {
      return json({
        'data': {'total_xp': totalXp, 'weekly_xp': 200},
      });
    }
    if (path.endsWith('/like') || path.endsWith('/save')) {
      return json({'data': {}});
    }
    return json({'message': 'not found'}, 404);
  });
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
  return (container, server);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signed in, the feed comes from the server', () async {
    final (container, _) = await _signedIn();
    await container.read(feedsViewModelProvider.notifier).refreshFromServer();

    final state = container.read(feedsViewModelProvider);
    expect(state.posts.map((p) => p.id), ['7', '8']);
    // The user's own server post maps to the local "kamu" author.
    expect(state.posts[1].authorId, 'kamu');
    expect(
      state.posts.first.imagePath,
      'http://fake.local/storage/posts/7.jpg',
    );
    expect(state.posts.first.hashtags, ['#candi']);
    expect(state.likedPostIds, {'7'});
  });

  test('publishPost uploads and reports the XP the server gave', () async {
    final (container, server) = await _signedIn();
    container
        .read(userProgressProvider.notifier)
        .applyCheckInXp(awarded: 0, newTotalXp: 3600);

    final result = await container
        .read(feedsViewModelProvider.notifier)
        .publishPost(
          caption: 'Baru',
          location: 'Magelang',
          imagePath: 'assets/images/destination_borobudur.png',
          hashtags: const ['#candi'],
        );

    expect(result.isSuccess, isTrue);
    expect(result.xpGained, 150);
    expect(container.read(userProgressProvider).totalXp, 3750);
    final upload = server.requests.whereType<http.Request>().singleWhere(
      (r) => r.method == 'POST' && r.url.path == '/api/posts',
    );
    final body = latin1.decode(upload.bodyBytes);
    expect(body, contains('name="hashtags[0]"'));
    expect(body, contains('name="images[0]"'));
    expect(container.read(feedsViewModelProvider).posts.first.authorId, 'kamu');
  });

  test(
    'publishing several photos sends one post with an ordered gallery',
    () async {
      final (container, server) = await _signedIn();
      container
          .read(userProgressProvider.notifier)
          .applyCheckInXp(awarded: 0, newTotalXp: 3600);
      server.createdPostImages = [
        '/storage/posts/9-first.jpg',
        '/storage/posts/9-second.jpg',
        '/storage/posts/9-third.jpg',
      ];

      final result = await container
          .read(feedsViewModelProvider.notifier)
          .publishPost(
            caption: 'Trip bareng',
            location: 'Magelang',
            images: const [
              'assets/images/destination_borobudur.png',
              'assets/images/destination_pantai_pink.png',
              'assets/images/feeds/feed_danau_toba.png',
            ],
          );

      expect(result.isSuccess, isTrue);
      expect(result.xpGained, 150);
      expect(server.totalXp, 3750);
      expect(
        server.requests.where(
          (request) =>
              request.method == 'POST' && request.url.path == '/api/posts',
        ),
        hasLength(1),
      );
      final upload = server.requests.whereType<http.Request>().singleWhere(
        (request) =>
            request.method == 'POST' && request.url.path == '/api/posts',
      );
      final body = latin1.decode(upload.bodyBytes);
      expect(body, contains('name="images[0]"'));
      expect(body, contains('name="images[1]"'));
      expect(body, contains('name="images[2]"'));
      expect(body, isNot(contains('name="image"')));

      final post = container.read(feedsViewModelProvider).posts.first;
      expect(post.id, '9');
      expect(post.allImages, [
        'http://fake.local/storage/posts/9-first.jpg',
        'http://fake.local/storage/posts/9-second.jpg',
        'http://fake.local/storage/posts/9-third.jpg',
      ]);
    },
  );

  test('publishStory uploads and reports the story XP', () async {
    final (container, server) = await _signedIn();
    container
        .read(userProgressProvider.notifier)
        .applyCheckInXp(awarded: 0, newTotalXp: 3600);

    final result = await container
        .read(feedsViewModelProvider.notifier)
        .publishStory(
          imagePath: 'assets/images/destination_borobudur.png',
          caption: 'Pagi',
        );

    expect(result.xpGained, 50);
    expect(
      server.requests.any(
        (r) => r.method == 'POST' && r.url.path == '/api/stories',
      ),
      isTrue,
    );
  });

  test('likes and saves of server posts are sent to the server', () async {
    final (container, server) = await _signedIn();
    final notifier = container.read(feedsViewModelProvider.notifier);
    await notifier.refreshFromServer();

    notifier.toggleLike('8');
    notifier.toggleSaved('8');
    // Sample posts (non-numeric ids) stay local.
    notifier.toggleLike('post-sample');
    await Future<void>.delayed(Duration.zero);

    final calls = server.requests
        .where((r) => r.method == 'POST')
        .map((r) => r.url.path)
        .toList();
    expect(calls, containsAll(['/api/posts/8/like', '/api/posts/8/save']));
    expect(calls.where((p) => p.contains('post-sample')), isEmpty);
  });

  test(
    'a new story from an already-viewed author becomes unseen again',
    () async {
      final (container, server) = await _signedIn();
      server.stories = [
        {
          'user_id': '15',
          'name': 'Ana',
          'has_unseen': false,
          'items': [
            {'id': '101', 'image_path': '/stories/101.jpg'},
          ],
        },
      ];
      final notifier = container.read(feedsViewModelProvider.notifier);
      await notifier.refreshFromServer();
      expect(
        container.read(feedsViewModelProvider).viewedStoryUserIds,
        contains('15'),
      );

      server.stories = [
        {
          'user_id': '15',
          'name': 'Ana',
          'has_unseen': true,
          'items': [
            {'id': '102', 'image_path': '/stories/102.jpg'},
          ],
        },
      ];
      await notifier.refreshFromServer();
      expect(
        container.read(feedsViewModelProvider).viewedStoryUserIds,
        isNot(contains('15')),
      );

      notifier.markStoryAsViewed('15');
      await Future<void>.delayed(Duration.zero);
      expect(
        server.requests.any(
          (request) =>
              request.method == 'POST' &&
              request.url.path == '/api/stories/102/view',
        ),
        isTrue,
      );
    },
  );

  test('without sign-in, posts stay on the device with no XP', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sub = container.listen(feedsViewModelProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(sessionProvider.future);
    await Future<void>.delayed(Duration.zero);
    final before = container.read(userProgressProvider).totalXp;

    final result = await container
        .read(feedsViewModelProvider.notifier)
        .publishPost(caption: 'Offline', location: 'Magelang');

    expect(result.isOnline, isFalse);
    expect(
      container.read(feedsViewModelProvider).posts.first.caption,
      'Offline',
    );
    expect(container.read(userProgressProvider).totalXp, before);
  });
}
