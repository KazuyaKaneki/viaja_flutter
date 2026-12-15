import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';

/// Destinations offered by the Feeds search, most popular first; the same
/// catalogue Jelajah shows.
final feedDestinationsProvider = Provider<List<FeedDestination>>((ref) {
  final destinations =
      [...ref.watch(searchRepositoryProvider).getDestinations()]..sort((a, b) {
        final byScore = b.trendingScore.compareTo(a.trendingScore);
        return byScore != 0 ? byScore : a.name.compareTo(b.name);
      });
  return [
    for (final destination in destinations)
      FeedDestination(
        id: destination.id,
        name: destination.name,
        location: destination.location,
        imagePath: destination.imagePath,
        rating: destination.rating.toStringAsFixed(1),
        distance: '',
        category: destination.category,
        postsCount: '${destination.reviewCount} ulasan',
      ),
  ];
});
