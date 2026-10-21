import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/search/data/repositories/search_repository.dart';
import 'package:viaja_app/features/search/domain/models/destination.dart';
import 'package:viaja_app/features/search/domain/models/destination_review.dart';

enum DestinationSort { popular, nearest }

enum TicketPriceBand { free, under25k, between25kAnd50k, over50k }

class SearchFilters {
  static const double distanceLimitMaxKm = 1500;
  static const double distanceStepKm = 50;

  final double maxDistanceKm;
  final double minimumRating;
  final String? difficulty;
  final TicketPriceBand? ticketPriceBand;
  final String? adventureCategory;

  const SearchFilters({
    this.maxDistanceKm = distanceLimitMaxKm,
    this.minimumRating = 0,
    this.difficulty,
    this.ticketPriceBand,
    this.adventureCategory,
  });

  const SearchFilters.figmaDefaults()
      : maxDistanceKm = distanceLimitMaxKm,
        minimumRating = 4.5,
        difficulty = 'Sedang',
        ticketPriceBand = TicketPriceBand.under25k,
        adventureCategory = 'Gunung & Alam';

  bool get hasDistanceLimit => maxDistanceKm < distanceLimitMaxKm;

  String get distanceLabel => hasDistanceLimit
      ? '≤ ${AppNumberFormatter.formatThousands(maxDistanceKm.round())} km'
      : 'Semua jarak';

  SearchFilters copyWith({
    double? maxDistanceKm,
    double? minimumRating,
    String? difficulty,
    bool clearDifficulty = false,
    TicketPriceBand? ticketPriceBand,
    bool clearTicketPriceBand = false,
    String? adventureCategory,
    bool clearAdventureCategory = false,
  }) {
    return SearchFilters(
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minimumRating: minimumRating ?? this.minimumRating,
      difficulty: clearDifficulty ? null : difficulty ?? this.difficulty,
      ticketPriceBand: clearTicketPriceBand
          ? null
          : ticketPriceBand ?? this.ticketPriceBand,
      adventureCategory: clearAdventureCategory
          ? null
          : adventureCategory ?? this.adventureCategory,
    );
  }
}

class SearchState {
  final List<Destination> destinations;
  final List<DestinationReview> reviews;
  final String query;
  final List<String> searchHistory;
  final String? category;
  final String? discoverCategory;
  final DestinationSort sort;
  final bool sortTouched;
  final Set<String> favorites;
  final ReviewDraft? reviewDraft;
  final SearchFilters? activeFilters;
  final SearchFilters? filterDraft;

  const SearchState({
    required this.destinations,
    required this.reviews,
    this.query = '',
    this.searchHistory = const [
      'Candi Borobudur, Magelang',
      'Kawah Ijen, Banyuwangi',
      'Pantai Pink, Komodo NTT',
      'Ranu Kumbolo & Semeru',
    ],
    this.category,
    this.discoverCategory,
    this.sort = DestinationSort.nearest,
    this.sortTouched = false,
    this.favorites = const {},
    this.reviewDraft,
    this.activeFilters,
    this.filterDraft,
  });

  SearchState copyWith({
    List<Destination>? destinations,
    List<DestinationReview>? reviews,
    String? query,
    List<String>? searchHistory,
    String? category,
    bool clearCategory = false,
    String? discoverCategory,
    bool clearDiscoverCategory = false,
    DestinationSort? sort,
    bool? sortTouched,
    Set<String>? favorites,
    ReviewDraft? reviewDraft,
    bool clearDraft = false,
    SearchFilters? activeFilters,
    bool clearActiveFilters = false,
    SearchFilters? filterDraft,
    bool clearFilterDraft = false,
  }) {
    return SearchState(
      destinations: destinations ?? this.destinations,
      reviews: reviews ?? this.reviews,
      query: query ?? this.query,
      searchHistory: searchHistory ?? this.searchHistory,
      category: clearCategory ? null : category ?? this.category,
      discoverCategory: clearDiscoverCategory
          ? null
          : discoverCategory ?? this.discoverCategory,
      sort: sort ?? this.sort,
      sortTouched: sortTouched ?? this.sortTouched,
      favorites: favorites ?? this.favorites,
      reviewDraft: clearDraft ? null : reviewDraft ?? this.reviewDraft,
      activeFilters:
          clearActiveFilters ? null : activeFilters ?? this.activeFilters,
      filterDraft: clearFilterDraft ? null : filterDraft ?? this.filterDraft,
    );
  }
}

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(),
);

class SearchViewModel extends Notifier<SearchState> {
  late SearchRepository _repository;

  @override
  SearchState build() {
    _repository = ref.read(searchRepositoryProvider);
    return SearchState(
      destinations: _repository.getDestinations(),
      reviews: _repository.getReviews(),
    );
  }

  List<Destination> get filteredDestinations {
    return _filterDestinations(state.activeFilters);
  }

  List<Destination> get filterPreviewDestinations =>
      _filterDestinations(state.filterDraft);

  List<Destination> _filterDestinations(SearchFilters? filters) {
    final normalizedQuery = state.query.trim().toLowerCase();
    final queryTerms = normalizedQuery
        .split(RegExp(r'[\s,/&]+'))
        .where((term) => term.isNotEmpty)
        .toList();
    final results = state.destinations.where((destination) {
      final searchableText = [
        destination.name,
        destination.location,
        destination.category,
        destination.adventureCategory,
        ...destination.tags,
      ].join(' ').toLowerCase();
      final matchesQuery = queryTerms.every((term) =>
          searchableText.contains(term) ||
          (term == 'ntt' && searchableText.contains('nusa tenggara timur')));
      final matchesCategory =
          state.category == null ||
          destination.adventureCategory == state.category;
      final matchesDistance = filters == null ||
          !filters.hasDistanceLimit ||
          destination.distanceKm <= filters.maxDistanceKm;
      final matchesRating =
          filters == null || destination.rating >= filters.minimumRating;
      final matchesDifficulty = filters?.difficulty == null ||
          destination.difficulty == filters?.difficulty;
      final matchesTicketPrice = _matchesTicketPrice(destination, filters);
      final matchesAdventureCategory = filters?.adventureCategory == null ||
          destination.adventureCategory == filters?.adventureCategory;
      return matchesQuery &&
          matchesCategory &&
          matchesDistance &&
          matchesRating &&
          matchesDifficulty &&
          matchesTicketPrice &&
          matchesAdventureCategory;
    }).toList();
    if (!state.sortTouched) return results;
    if (state.sort == DestinationSort.nearest) {
      results.sort((first, second) => first.distanceKm.compareTo(second.distanceKm));
    } else {
      results.sort((first, second) => second.rating.compareTo(first.rating));
    }
    return results;
  }

  bool _matchesTicketPrice(Destination destination, SearchFilters? filters) {
    final band = filters?.ticketPriceBand;
    if (band == null) return true;
    return switch (band) {
      TicketPriceBand.free => destination.ticketPriceValue == 0,
      TicketPriceBand.under25k =>
        destination.ticketPriceValue > 0 && destination.ticketPriceValue < 25000,
      TicketPriceBand.between25kAnd50k =>
        destination.ticketPriceValue >= 25000 &&
            destination.ticketPriceValue <= 50000,
      TicketPriceBand.over50k => destination.ticketPriceValue > 50000,
    };
  }

  List<DestinationReview> reviewsFor(String destinationId) => state.reviews
      .where((review) => review.destinationId == destinationId)
      .toList();

  int categoryCount(String? category) => state.destinations
      .where((destination) =>
          category == null || destination.adventureCategory == category)
      .length;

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

  void setQuery(String value) => state = state.copyWith(query: value);

  static const List<String> discoverCategories = [
    'Gunung & Alam',
    'Wisata Budaya',
    'Bahari & Pantai',
  ];

  List<Destination> get _discoverDestinations => state.destinations
      .where((destination) =>
          state.discoverCategory == null ||
          destination.adventureCategory == state.discoverCategory)
      .toList();

  List<Destination> get trendingDestinations {
    final results = _discoverDestinations
      ..sort((first, second) {
        final byScore = second.trendingScore.compareTo(first.trendingScore);
        if (byScore != 0) return byScore;
        return first.name.compareTo(second.name);
      });
    return List.unmodifiable(results.take(3));
  }

  List<Destination> get popularDestinations {
    final results = _discoverDestinations
      ..sort((first, second) {
        final byRating = second.rating.compareTo(first.rating);
        if (byRating != 0) return byRating;
        return second.reviewCount.compareTo(first.reviewCount);
      });
    return List.unmodifiable(results.take(4));
  }

  void setDiscoverCategory(String? category) {
    state = state.copyWith(
      discoverCategory: category,
      clearDiscoverCategory: category == null,
    );
  }

  void openAllDiscoverDestinations() {
    setCategory(state.discoverCategory);
    state = state.copyWith(
      query: '',
      sort: DestinationSort.popular,
      sortTouched: true,
    );
  }

  List<String> get popularKeywords => _repository.getPopularKeywords();

  void submitSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    final history = [
      query,
      ...state.searchHistory.where(
        (item) => item.toLowerCase() != query.toLowerCase(),
      ),
    ].take(8).toList(growable: false);
    state = state.copyWith(query: query, searchHistory: history);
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

  void setCategory(String? category) {
    final activeFilters = state.activeFilters;
    final updatedFilters = category != null && activeFilters != null
        ? activeFilters.copyWith(clearAdventureCategory: true)
        : activeFilters;
    state = state.copyWith(
      category: category,
      clearCategory: category == null,
      activeFilters: updatedFilters,
    );
  }

  void setSort(DestinationSort sort) => state = state.copyWith(
        sort: sort,
        sortTouched: true,
      );

  void beginFilter() {
    state = state.copyWith(
      filterDraft: state.activeFilters ?? const SearchFilters.figmaDefaults(),
    );
  }

  void setFilterDistance(double distanceKm) {
    final draft = state.filterDraft;
    if (draft == null) return;
    state = state.copyWith(
      filterDraft: draft.copyWith(maxDistanceKm: distanceKm),
    );
  }

  void setFilterRating(double rating) {
    final draft = state.filterDraft;
    if (draft == null) return;
    state = state.copyWith(
      filterDraft: draft.copyWith(minimumRating: rating),
    );
  }

  void setFilterDifficulty(String? difficulty) {
    final draft = state.filterDraft;
    if (draft == null) return;
    state = state.copyWith(
      filterDraft: difficulty == null
          ? draft.copyWith(clearDifficulty: true)
          : draft.copyWith(difficulty: difficulty),
    );
  }

  void setFilterTicketPrice(TicketPriceBand? priceBand) {
    final draft = state.filterDraft;
    if (draft == null) return;
    state = state.copyWith(
      filterDraft: priceBand == null
          ? draft.copyWith(clearTicketPriceBand: true)
          : draft.copyWith(ticketPriceBand: priceBand),
    );
  }

  void setFilterAdventureCategory(String? category) {
    final draft = state.filterDraft;
    if (draft == null) return;
    state = state.copyWith(
      filterDraft: category == null
          ? draft.copyWith(clearAdventureCategory: true)
          : draft.copyWith(adventureCategory: category),
    );
  }

  void resetFilterDraft() {
    state = state.copyWith(filterDraft: const SearchFilters());
  }

  void applyFilterDraft() {
    final draft = state.filterDraft;
    if (draft == null) return;
    state = state.copyWith(
      clearCategory: true,
      activeFilters: draft,
      clearFilterDraft: true,
    );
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
    if (draft == null || draft.photos.length >= 4 || draft.photos.contains(path)) {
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
    state = state.copyWith(
      reviews: _repository.getReviews(),
    );
    return true;
  }
}

final searchViewModelProvider =
    NotifierProvider<SearchViewModel, SearchState>(SearchViewModel.new);
