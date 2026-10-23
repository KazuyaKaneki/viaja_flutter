import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/remote_destination.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/auth/data/repositories/auth_repository.dart';
import 'package:viaja_app/features/search/data/repositories/destination_review_remote_repository.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';

import '../../helpers/fake_auth_repository.dart';

const _borobudur = DestinationCatalog.candiBorobudurId;

Map<String, dynamic> _review({
  String id = '12',
  String name = 'Rani',
  int rating = 5,
  bool mine = false,
  String createdAt = '2026-10-23T03:00:00+00:00',
}) => {
  'id': id,
  'destination_id': '5',
  'author_id': '7',
  'author_name': name,
  'author_avatar': null,
  'author_level': 'Level 3',
  'rating': rating,
  'comment': 'Candinya megah sekali.',
  'photos': ['http://api.test/storage/reviews/a.jpg'],
  'created_at': createdAt,
  'is_mine': mine,
};

Map<String, dynamic> _summary(List<Map<String, dynamic>> reviews) => {
  'destination_id': '5',
  'destination_name': 'Candi Borobudur',
  'average_rating': reviews.isEmpty ? null : 4.5,
  'reviews_count': reviews.length,
  'my_review': null,
  'reviews': reviews,
};

ProviderContainer _container(MockClientHandler handler) {
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      apiClientProvider.overrideWithValue(
        ApiClient(baseUrl: 'http://api.test', client: MockClient(handler)),
      ),
      searchRepositoryProvider.overrideWithValue(
        SearchRepository(
          overlay: const DestinationOverlay(
            byCatalogId: {
              _borobudur: RemoteDestination(id: 5, name: 'Candi Borobudur'),
            },
          ),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('DestinationReviewServerMapper', () {
    test('maps a server review', () {
      final review = DestinationReviewServerMapper.review(
        _review(mine: true),
        destinationId: _borobudur,
        now: DateTime.utc(2026, 10, 25, 3).toLocal(),
      );

      expect(review.id, '12');
      expect(review.destinationId, _borobudur);
      expect(review.author, 'Rani');
      expect(review.avatarPath, DestinationReviewServerMapper.defaultAvatar);
      expect(review.authorLevel, 'Level 3');
      expect(review.rating, 5);
      expect(review.photos, ['http://api.test/storage/reviews/a.jpg']);
      expect(review.isCurrentUser, isTrue);
      expect(review.dateLabel, '2 hari lalu');
    });

    test('relative dates', () {
      final now = DateTime(2026, 10, 23, 12);
      String label(Duration age) =>
          DestinationReviewServerMapper.relativeDate(now.subtract(age), now);

      expect(label(const Duration(seconds: 20)), 'Baru saja');
      expect(label(const Duration(minutes: 5)), '5 menit lalu');
      expect(label(const Duration(hours: 3)), '3 jam lalu');
      expect(label(const Duration(days: 9)), '1 minggu lalu');
      expect(
        DestinationReviewServerMapper.relativeDate(DateTime(2026, 8, 2), now),
        '2 Agu 2026',
      );
    });
  });

  test('server file URLs on 127.0.0.1 load from the app base URL', () async {
    final repository = DestinationReviewRemoteRepository(
      ApiClient(
        baseUrl: 'http://10.0.2.2:8000',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'data': _summary([
                {
                  ..._review(),
                  'author_avatar':
                      'http://127.0.0.1:8000/storage/avatars/r.jpg',
                  'photos': ['http://127.0.0.1:8000/storage/reviews/a.jpg'],
                },
              ]),
            }),
            200,
          ),
        ),
      ),
    );

    final summary = await repository.fetch(
      serverDestinationId: 5,
      destinationId: _borobudur,
    );

    expect(
      summary.reviews.single.avatarPath,
      'http://10.0.2.2:8000/storage/avatars/r.jpg',
    );
    expect(summary.reviews.single.photos, [
      'http://10.0.2.2:8000/storage/reviews/a.jpg',
    ]);
  });

  test('server reviews replace the sample, rating and count', () async {
    final container = _container((request) async {
      expect(request.url.path, '/api/destinations/5/reviews');
      return http.Response(
        jsonEncode({
          'data': _summary([
            _review(id: '2', name: 'Budi', rating: 4),
            _review(id: '1'),
          ]),
        }),
        200,
      );
    });
    final viewModel = container.read(searchViewModelProvider.notifier);
    final sampleCount = viewModel.reviewCountFor(_borobudur);
    expect(sampleCount, greaterThan(2));

    expect(await viewModel.loadReviews(_borobudur), isTrue);

    expect(viewModel.hasServerReviews(_borobudur), isTrue);
    expect(viewModel.reviewsFor(_borobudur).map((r) => r.author), [
      'Budi',
      'Rani',
    ]);
    expect(viewModel.reviewCountFor(_borobudur), 2);
    expect(viewModel.averageRatingFor(_borobudur), 4.5);
  });

  test('a destination nobody reviewed shows zero, not the sample', () async {
    final container = _container(
      (_) async => http.Response(jsonEncode({'data': _summary([])}), 200),
    );
    final viewModel = container.read(searchViewModelProvider.notifier);

    await viewModel.loadReviews(_borobudur);

    expect(viewModel.reviewsFor(_borobudur), isEmpty);
    expect(viewModel.reviewCountFor(_borobudur), 0);
    expect(viewModel.averageRatingFor(_borobudur), 0);
  });

  test('submitting posts the draft and reloads the list', () async {
    final posted = <Map<String, dynamic>>[];
    var serverReviews = <Map<String, dynamic>>[];
    final container = _container((request) async {
      if (request.method == 'POST') {
        posted.add(jsonDecode(request.body) as Map<String, dynamic>);
        serverReviews = [_review(id: '9', mine: true, rating: 4)];
        return http.Response(jsonEncode({'data': serverReviews.first}), 201);
      }
      return http.Response(jsonEncode({'data': _summary(serverReviews)}), 200);
    });
    final viewModel = container.read(searchViewModelProvider.notifier);
    viewModel.beginReview(_borobudur);

    expect(
      await viewModel.submitReview(),
      'Pilih rating dan tulis ulasan terlebih dahulu.',
    );

    viewModel
      ..setDraftRating(4)
      ..setDraftMessage('  Candinya megah sekali.  ');
    expect(await viewModel.submitReview(), isNull);

    expect(posted.single, {'rating': '4', 'comment': 'Candinya megah sekali.'});
    expect(viewModel.reviewsFor(_borobudur).single.isCurrentUser, isTrue);
    expect(container.read(searchViewModelProvider).isSubmittingReview, isFalse);
  });

  test('a validation error from the server is shown', () async {
    final container = _container(
      (_) async => http.Response(
        jsonEncode({
          'status': 422,
          'error': 'The comment field must be at least 5 characters.',
        }),
        422,
      ),
    );
    final viewModel = container.read(searchViewModelProvider.notifier);
    viewModel
      ..beginReview(_borobudur)
      ..setDraftRating(5)
      ..setDraftMessage('ok');

    expect(
      await viewModel.submitReview(),
      'The comment field must be at least 5 characters.',
    );
  });

  test(
    'a destination unknown to the server keeps the review on the phone',
    () async {
      var calls = 0;
      final container = _container((_) async {
        calls++;
        return http.Response('{}', 500);
      });
      final viewModel = container.read(searchViewModelProvider.notifier);
      const offlineId = DestinationCatalog.kawahIjenId;
      viewModel
        ..beginReview(offlineId)
        ..setDraftRating(5)
        ..setDraftMessage('Blue fire-nya keren.');

      expect(await viewModel.submitReview(), isNull);

      expect(calls, 0);
      expect(
        viewModel.reviewsFor(offlineId).first.message,
        'Blue fire-nya keren.',
      );
    },
  );
}
