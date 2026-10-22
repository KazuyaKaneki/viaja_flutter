import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';

class SearchState {
  final List<Destination> destinations;
  final List<DestinationReview> reviews;
  final List<String> searchHistory;
  final Set<String> favorites;
  final ReviewDraft? reviewDraft;

  const SearchState({
    required this.destinations,
    required this.reviews,
    this.searchHistory = const [
      'Candi Borobudur, Magelang',
      'Kawah Ijen, Banyuwangi',
      'Pantai Pink, Komodo NTT',
      'Ranu Kumbolo & Semeru',
    ],
    this.favorites = const {},
    this.reviewDraft,
  });

  SearchState copyWith({
    List<Destination>? destinations,
    List<DestinationReview>? reviews,
    List<String>? searchHistory,
    Set<String>? favorites,
    ReviewDraft? reviewDraft,
    bool clearDraft = false,
  }) {
    return SearchState(
      destinations: destinations ?? this.destinations,
      reviews: reviews ?? this.reviews,
      searchHistory: searchHistory ?? this.searchHistory,
      favorites: favorites ?? this.favorites,
      reviewDraft: clearDraft ? null : reviewDraft ?? this.reviewDraft,
    );
  }
}

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(
    overlay: ref.watch(destinationDirectoryProvider),
    origin: ref.watch(coarseUserLocationProvider),
  ),
);

class SearchViewModel extends Notifier<SearchState> {
  late SearchRepository _repository;

  @override
  SearchState build() {
    _repository = ref.watch(searchRepositoryProvider);
    return SearchState(
      destinations: _repository.getDestinations(),
      reviews: _repository.getReviews(),
    );
  }

  List<DestinationReview> reviewsFor(String destinationId) => state.reviews
      .where((review) => review.destinationId == destinationId)
      .toList();

  Destination? destinationById(String id) => _repository.findDestination(id);

  double averageRatingFor(String destinationId) {
    final reviews = reviewsFor(destinationId);
    final destination = destinationById(destinationId);
    if (destination == null) return 0;
    final newReviews = reviews.where((review) => review.isCurrentUser).toList();
    if (newReviews.isEmpty) return destination.rating;
    final combinedRating = newReviews.fold<double>(
      destination.rating * destination.reviewCount,
      (total, review) => total + review.rating,
    );
    return combinedRating / (destination.reviewCount + newReviews.length);
  }

  List<Destination> get trendingDestinations {
    final results = [...state.destinations]
      ..sort((first, second) {
        final byScore = second.trendingScore.compareTo(first.trendingScore);
        if (byScore != 0) return byScore;
        return first.name.compareTo(second.name);
      });
    return List.unmodifiable(results.take(3));
  }

  List<Destination> get popularDestinations {
    final results = [...state.destinations]
      ..sort((first, second) {
        final byRating = second.rating.compareTo(first.rating);
        if (byRating != 0) return byRating;
        return second.reviewCount.compareTo(first.reviewCount);
      });
    return List.unmodifiable(results.take(4));
  }

  List<Destination> destinationsMatching(String query) {
    final terms = query
        .trim()
        .toLowerCase()
        .split(RegExp(r'[\s,/&]+'))
        .where((term) => term.isNotEmpty)
        .toList();
    if (terms.isEmpty) return const [];
    return state.destinations.where((destination) {
      final searchable = [
        destination.name,
        destination.location,
        destination.category,
        destination.adventureCategory,
        ...destination.tags,
      ].join(' ').toLowerCase();
      return terms.every(
        (term) =>
            searchable.contains(term) ||
            (term == 'ntt' && searchable.contains('nusa tenggara timur')),
      );
    }).toList();
  }

  void recordSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    final history = [
      query,
      ...state.searchHistory.where(
        (item) => item.toLowerCase() != query.toLowerCase(),
      ),
    ].take(8).toList(growable: false);
    state = state.copyWith(searchHistory: history);
  }

  void removeSearchHistory(String value) {
    state = state.copyWith(
      searchHistory: state.searchHistory
          .where((item) => item != value)
          .toList(growable: false),
    );
  }

  void clearSearchHistory() {
    state = state.copyWith(searchHistory: const []);
  }

  void toggleFavorite(String destinationId) {
    final updated = {...state.favorites};
    if (!updated.add(destinationId)) updated.remove(destinationId);
    state = state.copyWith(favorites: updated);
  }

  void beginReview(String destinationId) {
    state = state.copyWith(
      reviewDraft: ReviewDraft(destinationId: destinationId),
    );
  }

  void clearReviewDraft() {
    if (state.reviewDraft == null) return;
    state = state.copyWith(clearDraft: true);
  }

  void setDraftRating(double rating) {
    final draft = state.reviewDraft;
    if (draft == null) return;
    state = state.copyWith(reviewDraft: draft.copyWith(rating: rating));
  }

  void setDraftMessage(String message) {
    final draft = state.reviewDraft;
    if (draft == null) return;
    state = state.copyWith(reviewDraft: draft.copyWith(message: message));
  }

  bool addDraftPhoto(String path) {
    final draft = state.reviewDraft;
    if (draft == null ||
        draft.photos.length >= 4 ||
        draft.photos.contains(path)) {
      return false;
    }
    state = state.copyWith(
      reviewDraft: draft.copyWith(photos: [...draft.photos, path]),
    );
    return true;
  }

  void removeDraftPhoto(String path) {
    final draft = state.reviewDraft;
    if (draft == null) return;
    state = state.copyWith(
      reviewDraft: draft.copyWith(
        photos: draft.photos.where((photo) => photo != path).toList(),
      ),
    );
  }

  bool submitReview() {
    final draft = state.reviewDraft;
    if (draft == null || draft.rating == 0 || draft.message.trim().isEmpty) {
      return false;
    }
    final review = DestinationReview(
      destinationId: draft.destinationId,
      author: 'Kamu',
      avatarPath: 'assets/images/avatar_user.png',
      dateLabel: 'Baru saja',
      rating: draft.rating,
      message: draft.message.trim(),
      photos: List.unmodifiable(draft.photos),
      isCurrentUser: true,
    );
    _repository.addReview(review);
    state = state.copyWith(reviews: _repository.getReviews());
    return true;
  }
}

final searchViewModelProvider = NotifierProvider<SearchViewModel, SearchState>(
  SearchViewModel.new,
);
