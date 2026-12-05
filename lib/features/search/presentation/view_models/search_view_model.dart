import 'package:viaja_app/core/location/user_location_provider.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/features/exploration/presentation/providers/favorite_destinations_provider.dart';
import 'package:viaja_app/features/search/data/repositories/destination_review_remote_repository.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';

class SearchState {
  final List<Destination> destinations;
  final List<DestinationReview> reviews;
  final List<String> searchHistory;
  final Set<String> favorites;
  final ReviewDraft? reviewDraft;

  /// Server reviews per destination id, once loaded.
  final Map<String, ServerReviewSummary> serverReviews;
  final bool isSubmittingReview;

  const SearchState({
    required this.destinations,
    required this.reviews,
    // Starts empty: only what the user actually searched is shown.
    this.searchHistory = const [],
    this.favorites = const {},
    this.reviewDraft,
    this.serverReviews = const {},
    this.isSubmittingReview = false,
  });

  SearchState copyWith({
    List<Destination>? destinations,
    List<DestinationReview>? reviews,
    List<String>? searchHistory,
    Set<String>? favorites,
    ReviewDraft? reviewDraft,
    bool clearDraft = false,
    Map<String, ServerReviewSummary>? serverReviews,
    bool? isSubmittingReview,
  }) {
    return SearchState(
      destinations: destinations ?? this.destinations,
      reviews: reviews ?? this.reviews,
      searchHistory: searchHistory ?? this.searchHistory,
      favorites: favorites ?? this.favorites,
      reviewDraft: clearDraft ? null : reviewDraft ?? this.reviewDraft,
      serverReviews: serverReviews ?? this.serverReviews,
      isSubmittingReview: isSubmittingReview ?? this.isSubmittingReview,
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
  final Set<String> _loadingMoreReviewDestinations = {};

  @override
  SearchState build() {
    _repository = ref.watch(searchRepositoryProvider);
    // Favorites are shared with Home and Eksplorasi.
    ref.listen<Set<String>>(explorationFavoritesProvider, (previous, next) {
      state = state.copyWith(favorites: next);
    });
    return SearchState(
      destinations: _repository.getDestinations(),
      reviews: _repository.getReviews(),
      favorites: ref.read(explorationFavoritesProvider),
    );
  }

  List<DestinationReview> reviewsFor(String destinationId) {
    final server = state.serverReviews[destinationId];
    if (server != null) return server.reviews;
    return state.reviews
        .where((review) => review.destinationId == destinationId)
        .toList();
  }

  /// True once the server's reviews of [destinationId] are loaded.
  bool hasServerReviews(String destinationId) =>
      state.serverReviews.containsKey(destinationId);

  final Map<String, int> _reviewPageByDestination = {};

  bool hasMoreReviews(String destinationId) =>
      state.serverReviews[destinationId]?.hasNextPage ?? false;

  bool isLoadingMoreReviews(String destinationId) =>
      _loadingMoreReviewDestinations.contains(destinationId);

  int reviewCountFor(String destinationId) {
    final server = state.serverReviews[destinationId];
    if (server != null) return server.reviewsCount;
    final destination = destinationById(destinationId);
    if (destination == null) return 0;
    return destination.reviewCount +
        reviewsFor(destinationId)
            .where((review) => review.isCurrentUser)
            .length;
  }

  Future<bool> loadReviews(String destinationId) async {
    final serverId = _repository.serverIdFor(destinationId);
    if (serverId == null) return false;
    try {
      final summary = await ref
          .read(destinationReviewRemoteRepositoryProvider)
          .fetch(serverDestinationId: serverId, destinationId: destinationId);
      if (!ref.mounted) return false;
      _reviewPageByDestination[destinationId] = 1;
      state = state.copyWith(
        serverReviews: {...state.serverReviews, destinationId: summary},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetches the next page while retaining the already visible reviews.
  Future<void> loadMoreReviews(String destinationId) async {
    final current = state.serverReviews[destinationId];
    if (current == null ||
        !current.hasNextPage ||
        !_loadingMoreReviewDestinations.add(destinationId)) {
      return;
    }
    try {
      final serverId = _repository.serverIdFor(destinationId);
      if (serverId == null) return;
      final nextPage = (_reviewPageByDestination[destinationId] ?? 1) + 1;
      final next = await ref
          .read(destinationReviewRemoteRepositoryProvider)
          .fetch(
            serverDestinationId: serverId,
            destinationId: destinationId,
            page: nextPage,
          );
      if (!ref.mounted) return;
      _reviewPageByDestination[destinationId] = nextPage;
      final knownIds = current.reviews.map((review) => review.id).toSet();
      final merged = ServerReviewSummary(
        averageRating: next.averageRating,
        reviewsCount: next.reviewsCount,
        reviews: [
          ...current.reviews,
          ...next.reviews.where((review) => knownIds.add(review.id)),
        ],
        myReview: next.myReview ?? current.myReview,
        hasNextPage: next.hasNextPage,
      );
      state = state.copyWith(
        serverReviews: {...state.serverReviews, destinationId: merged},
      );
    } finally {
      _loadingMoreReviewDestinations.remove(destinationId);
    }
  }

  Destination? destinationById(String id) => _repository.findDestination(id);

  double averageRatingFor(String destinationId) {
    final server = state.serverReviews[destinationId];
    if (server != null) return server.averageRating ?? 0;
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
    ref.read(explorationFavoritesProvider.notifier).toggle(destinationId);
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

  /// Sends the draft to the server (or keeps it on the phone when the
  /// server does not know the destination). Returns null on success, else
  /// the message to show.
  Future<String?> submitReview() async {
    final draft = state.reviewDraft;
    if (draft == null || draft.rating == 0 || draft.message.trim().isEmpty) {
      return 'Pilih rating dan tulis ulasan terlebih dahulu.';
    }
    if (state.isSubmittingReview) return 'Ulasan sedang dikirim.';

    final serverId = _repository.serverIdFor(draft.destinationId);
    if (serverId == null) {
      _repository.addReview(
        DestinationReview(
          destinationId: draft.destinationId,
          author: 'Kamu',
          avatarPath: DestinationReviewServerMapper.defaultAvatar,
          dateLabel: 'Baru saja',
          rating: draft.rating,
          message: draft.message.trim(),
          photos: List.unmodifiable(draft.photos),
          isCurrentUser: true,
        ),
      );
      state = state.copyWith(reviews: _repository.getReviews());
      return null;
    }

    state = state.copyWith(isSubmittingReview: true);
    try {
      await ref
          .read(destinationReviewRemoteRepositoryProvider)
          .submit(
            serverDestinationId: serverId,
            destinationId: draft.destinationId,
            rating: draft.rating,
            comment: draft.message.trim(),
            photos: draft.photos,
          );
    } on ApiException catch (e) {
      if (ref.mounted) state = state.copyWith(isSubmittingReview: false);
      return e.statusCode == 422 && e.message.isNotEmpty
          ? e.message
          : 'Ulasan gagal dikirim. Coba lagi nanti.';
    } on http.ClientException {
      if (ref.mounted) state = state.copyWith(isSubmittingReview: false);
      return 'Tidak dapat terhubung ke server. Periksa koneksi lalu coba lagi.';
    } catch (_) {
      if (ref.mounted) state = state.copyWith(isSubmittingReview: false);
      return 'Ulasan gagal dikirim. Coba lagi nanti.';
    }
    if (!ref.mounted) return null;
    state = state.copyWith(isSubmittingReview: false);
    await loadReviews(draft.destinationId);
    return null;
  }

  Future<bool> deleteMyReview(String destinationId, {String? reviewId}) async {
    final serverId = _repository.serverIdFor(destinationId);
    if (serverId == null) {
      final updated = state.reviews
          .where(
            (r) =>
                !(r.destinationId == destinationId &&
                    r.isCurrentUser &&
                    (reviewId == null || r.id == reviewId)),
          )
          .toList();
      state = state.copyWith(reviews: updated);
      return true;
    }

    try {
      await ref
          .read(destinationReviewRemoteRepositoryProvider)
          .deleteReview(serverDestinationId: serverId, reviewId: reviewId);
      if (!ref.mounted) return true;
      await loadReviews(destinationId);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final searchViewModelProvider = NotifierProvider<SearchViewModel, SearchState>(
  SearchViewModel.new,
);
