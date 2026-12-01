import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/services/feeds_api_service.dart';

class MockHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.BaseRequest request) handler;

  MockHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
    );
  }
}

void main() {
  group('FeedsApiService', () {
    test('getPosts sends GET request with query params', () async {
      late Uri capturedUri;
      late String capturedMethod;

      final mockClient = MockHttpClient((request) async {
        capturedUri = request.url;
        capturedMethod = request.method;
        return http.Response(
          jsonEncode({
            'data': [
              {'id': 1, 'caption': 'Sunset di Bromo', 'likes_count': 5},
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);

      final result = await service.getPosts(
        page: 2,
        perPage: 10,
        search: 'bromo',
        userId: '5',
        destinationId: '12',
      );

      expect(capturedMethod, 'GET');
      expect(capturedUri.path, '/api/posts');
      expect(capturedUri.queryParameters['page'], '2');
      expect(capturedUri.queryParameters['per_page'], '10');
      expect(capturedUri.queryParameters['search'], 'bromo');
      expect(capturedUri.queryParameters['user_id'], '5');
      expect(capturedUri.queryParameters['destination_id'], '12');
      expect(result['data'], isA<List>());
    });

    test('getPostById sends GET request with id', () async {
      late Uri capturedUri;
      late String capturedMethod;

      final mockClient = MockHttpClient((request) async {
        capturedUri = request.url;
        capturedMethod = request.method;
        return http.Response(
          jsonEncode({
            'data': {'id': 99, 'caption': 'Detail Post'},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);

      final result = await service.getPostById('99');

      expect(capturedMethod, 'GET');
      expect(capturedUri.path, '/api/posts/99');
      expect(result['data']['id'], 99);
    });

    test(
      'createPost sends multipart POST request with fields and files',
      () async {
        late http.BaseRequest capturedRequest;

        final mockClient = MockHttpClient((request) async {
          capturedRequest = request;
          return http.Response(
            jsonEncode({
              'message': 'Post created',
              'data': {'id': 101, 'caption': 'Post Baru'},
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        });

        final apiClient = ApiClient(client: mockClient);
        final service = FeedsApiService(apiClient);

        final result = await service.createPost(
          caption: 'Post Baru #Test',
          location: 'Magelang',
          hashtags: const ['Test'],
          missionId: 4,
          imageBytes: [1, 2, 3, 4],
          imageFileName: 'test.jpg',
        );

        expect(capturedRequest.method, 'POST');
        expect(capturedRequest.url.path, '/api/posts');
        expect(capturedRequest, isA<http.MultipartRequest>());

        final multipart = capturedRequest as http.MultipartRequest;
        // The server takes the author from the token.
        expect(multipart.fields.containsKey('user_id'), isFalse);
        expect(multipart.fields['caption'], 'Post Baru #Test');
        expect(multipart.fields['location'], 'Magelang');
        expect(multipart.fields['hashtags[0]'], 'Test');
        expect(multipart.fields['mission_id'], '4');
        expect(multipart.files.length, 1);
        expect(multipart.files.first.field, 'image');
        expect(multipart.files.first.filename, 'test.jpg');
        expect(result['message'], 'Post created');
      },
    );

    test('likePost sends POST and unlikePost sends DELETE', () async {
      final paths = <String>[];
      final methods = <String>[];

      final mockClient = MockHttpClient((request) async {
        paths.add(request.url.path);
        methods.add(request.method);
        return http.Response(
          jsonEncode({'message': 'Success'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);

      await service.likePost('7');
      await service.unlikePost('7');

      expect(paths, ['/api/posts/7/like', '/api/posts/7/like']);
      expect(methods, ['POST', 'DELETE']);
    });

    test('savePost sends POST and unsavePost sends DELETE', () async {
      final paths = <String>[];
      final methods = <String>[];

      final mockClient = MockHttpClient((request) async {
        paths.add(request.url.path);
        methods.add(request.method);
        return http.Response(
          jsonEncode({'message': 'Success'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);

      await service.savePost('8');
      await service.unsavePost('8');

      expect(paths, ['/api/posts/8/save', '/api/posts/8/save']);
      expect(methods, ['POST', 'DELETE']);
    });

    test('getComments and addComment call proper endpoints', () async {
      late Uri getUri;
      late String postBody;
      late Uri postUri;

      final mockClient = MockHttpClient((request) async {
        if (request.method == 'GET') {
          getUri = request.url;
          return http.Response(
            jsonEncode({
              'data': [
                {'id': 1, 'comment': 'Keren'},
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else {
          postUri = request.url;
          final req = request as http.Request;
          postBody = req.body;
          return http.Response(
            jsonEncode({
              'data': {'id': 2, 'comment': 'Mantap'},
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);

      final comments = await service.getComments('15', page: 1, perPage: 20);
      expect(getUri.path, '/api/posts/15/comments');
      expect(getUri.queryParameters['page'], '1');
      expect(getUri.queryParameters['per_page'], '20');
      expect(comments['data'], isNotEmpty);

      final newComment = await service.addComment(
        '15',
        userId: '1',
        comment: 'Mantap',
      );
      expect(postUri.path, '/api/posts/15/comments');
      final decoded = jsonDecode(postBody);
      expect(decoded['user_id'], '1');
      expect(decoded['comment'], 'Mantap');
      expect(newComment['data']['comment'], 'Mantap');
    });

    test('getLikedPosts and getSavedPosts call user me endpoints', () async {
      final paths = <String>[];

      final mockClient = MockHttpClient((request) async {
        paths.add(request.url.path);
        return http.Response(
          jsonEncode([
            {'id': 1, 'caption': 'Post'},
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);

      await service.getLikedPosts(page: 1, perPage: 15);
      await service.getSavedPosts(page: 1, perPage: 15);

      expect(paths, ['/api/me/liked-posts', '/api/me/saved-posts']);
    });

    test('deletePost sends DELETE request to posts endpoint', () async {
      late String path;
      late String method;

      final mockClient = MockHttpClient((request) async {
        path = request.url.path;
        method = request.method;
        return http.Response(
          jsonEncode({'message': 'Post deleted'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);

      final res = await service.deletePost('12');
      expect(path, '/api/posts/12');
      expect(method, 'DELETE');
      expect(res['message'], 'Post deleted');
    });
  });

  group('FeedsRemoteRepository', () {
    test('fetchPosts parses items and caches page 1', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 10,
                'caption': 'Indahnya Ranu Kumbolo #Gunung #Danau',
                'image_url': 'https://example.com/kumbolo.jpg',
                'likes_count': 120,
                'comments_count': 14,
                'shares_count': 3,
                'created_at': DateTime.now()
                    .subtract(const Duration(minutes: 5))
                    .toIso8601String(),
                'user': {
                  'id': 2,
                  'name': 'Bahrul Explorer',
                  'handle': '@bahrul',
                  'level': 'Lvl 12',
                  'avatar_url': 'https://example.com/avatar.jpg',
                },
                'destination': {'id': 4, 'name': 'Ranu Kumbolo'},
                'completed_mission': {'name': 'Misi Ranu Kumbolo', 'xp': 200},
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);

      final posts = await repository.fetchPosts(page: 1);

      expect(posts.length, 1);
      final post = posts.first;
      expect(post.id, '10');
      expect(post.author, 'Bahrul Explorer');
      expect(post.handle, '@bahrul');
      expect(post.location, 'Ranu Kumbolo');
      expect(post.level, 'Lvl 12');
      expect(post.imagePath, 'https://example.com/kumbolo.jpg');
      expect(post.allImages, ['https://example.com/kumbolo.jpg']);
      expect(post.likesCount, 120);
      expect(post.commentsCount, 14);
      expect(post.sharesCount, 3);
      expect(post.hashtags, contains('#Gunung'));
      expect(post.completedMission?.name, 'Misi Ranu Kumbolo');
      expect(post.completedMission?.xp, 200);
      expect(post.questLabel, 'Misi Selesai +200 XP');

      expect(repository.getPosts().first.id, '10');
    });

    test('the post handle comes from the author username', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 11,
                'caption': 'Senja',
                'created_at': DateTime.now().toIso8601String(),
                'user': {
                  'id': 3,
                  'name': 'Viaja Administrator',
                  'username': 'viaja_administrator',
                  'xp': 9000,
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final repository = FeedsRemoteRepository(
        FeedsApiService(ApiClient(client: mockClient)),
      );

      final posts = await repository.fetchPosts(page: 1);

      expect(posts.single.handle, '@viaja_administrator');
    });

    test('fetchPostById parses single post item', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 50,
              'caption': 'Kawah Ijen Blue Fire',
              'user': {'id': 1, 'name': 'Kamu'},
              'destination': {'name': 'Kawah Ijen'},
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);

      final post = await repository.fetchPostById('50');
      expect(post.id, '50');
      expect(post.caption, 'Kawah Ijen Blue Fire');
      expect(post.location, 'Kawah Ijen');
      expect(post.author, 'Kamu');
    });

    test('createPost inserts into cache', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response(
          jsonEncode({
            'data': {
              'id': 88,
              'caption': 'Post baru diunggah',
              'image_url': 'https://example.com/new.jpg',
              'user': {'id': 1, 'name': 'Kamu'},
            },
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);

      final created = await repository.createPost(
        caption: 'Post baru diunggah',
        imageBytes: [1, 2, 3],
      );

      expect(created.id, '88');
      expect(repository.getPosts().first.id, '88');
      expect(repository.getPosts().first.caption, 'Post baru diunggah');
    });

    test('likePost and unlikePost mutate cached post likesCount', () async {
      final mockClient = MockHttpClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 1,
                  'caption': 'Server post',
                  'user': {'id': 2, 'name': 'Explorer'},
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        final isLike = request.method == 'POST';
        return http.Response(
          jsonEncode({
            'data': {
              'post_id': 1,
              'liked': isLike,
              'likes_count': isLike ? 2401 : 2400,
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);
      await repository.fetchPosts(page: 1);

      final initialLikes = repository.getPosts().first.likesCount;
      final targetId = repository.getPosts().first.id;

      final liked = await repository.likePost(targetId);
      expect(liked, isTrue);
      expect(repository.getPosts().first.likesCount, initialLikes + 1);

      final unliked = await repository.unlikePost(targetId);
      expect(unliked, isFalse);
      expect(repository.getPosts().first.likesCount, initialLikes);
    });

    test('savePost and unsavePost return proper boolean status', () async {
      final mockClient = MockHttpClient((request) async {
        final isSave = request.method == 'POST';
        return http.Response(
          jsonEncode({
            'data': {'post_id': 1, 'saved': isSave},
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);

      final saveResult = await repository.savePost('1');
      expect(saveResult, isTrue);

      final unsaveResult = await repository.unsavePost('1');
      expect(unsaveResult, isFalse);
    });

    test('fetchComments and addComment cache comments', () async {
      final mockClient = MockHttpClient((request) async {
        if (request.method == 'GET') {
          if (request.url.path.endsWith('/posts')) {
            return http.Response(
              jsonEncode({
                'data': [
                  {
                    'id': 1,
                    'caption': 'Server post',
                    'user': {'id': 2, 'name': 'Explorer'},
                  },
                ],
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 100,
                  'user_id': 2,
                  'comment': 'Pemandangan luar biasa!',
                  'created_at': DateTime.now().toIso8601String(),
                  'user': {'name': 'Bahrul', 'level': 'Lvl 12'},
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        } else {
          return http.Response(
            jsonEncode({
              'data': {
                'id': 101,
                'user_id': 1,
                'comment': 'Terima kasih teman-teman!',
                'created_at': DateTime.now().toIso8601String(),
                'user': {'name': 'Kamu', 'level': 'Lvl 14'},
              },
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);
      await repository.fetchPosts(page: 1);

      final targetPostId = repository.getPosts().first.id;
      final initialCommentsCount = repository.getPosts().first.commentsCount;

      final comments = await repository.fetchComments(targetPostId);
      expect(comments.length, 1);
      expect(comments.first.text, 'Pemandangan luar biasa!');
      expect(comments.first.author, 'Bahrul');

      final newComment = await repository.addComment(
        targetPostId,
        userId: '1',
        comment: 'Terima kasih teman-teman!',
      );
      expect(newComment.id, '101');
      expect(newComment.isOwner, isTrue);

      final cachedList = repository.getInitialComments()[targetPostId];
      expect(cachedList?.length, 2);
      expect(
        repository.getPosts().first.commentsCount,
        initialCommentsCount + 1,
      );
    });

    test('fetchLikedPosts and fetchSavedPosts parse items correctly', () async {
      final mockClient = MockHttpClient((request) async {
        return http.Response(
          jsonEncode([
            {
              'id': 33,
              'caption': 'Post Tersimpan',
              'likes_count': 8,
              'saved_posts_count': 2,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);

      final liked = await repository.fetchLikedPosts();
      final saved = await repository.fetchSavedPosts();

      expect(liked.first.id, '33');
      expect(liked.first.caption, 'Post Tersimpan');
      expect(saved.first.id, '33');
    });

    test('deletePost removes post from cached list', () async {
      final mockClient = MockHttpClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 1,
                  'caption': 'Server post',
                  'user': {'id': 2, 'name': 'Explorer'},
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({'message': 'Deleted'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);
      await repository.fetchPosts(page: 1);

      final targetId = repository.getPosts().first.id;
      final initialCount = repository.getPosts().length;

      final deleted = await repository.deletePost(targetId);
      expect(deleted, isTrue);
      expect(repository.getPosts().length, initialCount - 1);
      expect(repository.getPosts().any((p) => p.id == targetId), isFalse);
    });

    test('empty server cache does not expose sample feature data', () {
      final apiClient = ApiClient(
        client: MockHttpClient((_) async {
          return http.Response('{}', 200);
        }),
      );
      final service = FeedsApiService(apiClient);
      final repository = FeedsRemoteRepository(service);

      expect(repository.getUsers(), hasLength(1)); // Signed-in user's own row.
      expect(
        repository.getStories(),
        hasLength(1),
      ); // Empty "Your Story" affordance.
      expect(repository.getSearchHistory(), isEmpty);
      expect(repository.getPopularHashtags(), isEmpty);
      expect(repository.getRecommendedTravelers(), isEmpty);
      expect(repository.getPopularDestinations(), isEmpty);
      expect(repository.getNotifications(), isEmpty);
      expect(repository.getTravelerProfile('bahrul'), isNull);
    });

    test('Riverpod providers resolve correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final service = container.read(feedsApiServiceProvider);
      final repo = container.read(feedsRemoteRepositoryProvider);

      expect(service, isA<FeedsApiService>());
      expect(repo, isA<FeedsRemoteRepository>());
    });
  });
}
