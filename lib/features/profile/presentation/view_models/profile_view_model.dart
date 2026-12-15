import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/profile/data/repositories/account_remote_repository.dart';
import 'package:viaja_app/features/profile/data/repositories/badge_remote_repository.dart';
import 'package:viaja_app/features/feeds/data/repositories/feeds_remote_repository.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:viaja_app/features/profile/data/repositories/profile_repository.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_repository.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/admin_curation_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/contributor_view_model.dart';
import 'package:viaja_app/features/profile/presentation/view_models/progress_badges.dart';
import 'package:viaja_app/features/streak/data/repositories/streak_repository.dart';
import 'package:viaja_app/features/streak/presentation/view_models/streak_view_model.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(),
);

class ProfileState {
  static List<String> get initialSelectedBadgeIds => const [];

  final UserProfile userProfile;
  final List<ProfileBadge> badges;
  final List<BadgeCatalogExtra> badgeCatalogExtras;
  final List<ProfilePhoto> photos;
  final List<FollowerUser> followers;
  final List<FollowerUser> following;
  final List<VisitedDestinationItem> destinations;
  final BadgeCategory selectedBadgeCategory;
  final String selectedBadgeStatusFilter;
  final GalleryLayoutMode galleryLayoutMode;
  /// Kategori galeri yang dicentang; kosong berarti semua foto.
  final List<String> selectedPhotoFilters;
  final String selectedSort;
  final FollowTab activeFollowTab;
  final String searchQuery;
  final List<String> selectedBadgeIds;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final String? usernameError;

  const ProfileState({
    required this.userProfile,
    this.badges = const [],
    this.badgeCatalogExtras = const [],
    this.photos = const [],
    this.followers = const [],
    this.following = const [],
    this.destinations = const [],
    this.selectedBadgeCategory = BadgeCategory.all,
    this.selectedBadgeStatusFilter = 'Semua',
    this.galleryLayoutMode = GalleryLayoutMode.twoColumn,
    this.selectedPhotoFilters = const [],
    this.selectedSort = 'Terbaru',
    this.activeFollowTab = FollowTab.following,
    this.searchQuery = '',
    this.selectedBadgeIds = const [],
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.usernameError,
  });

  List<ProfileBadge> get featuredBadges {
    final map = {for (final b in badges) b.id: b};
    final result = <ProfileBadge>[];
    for (final id in selectedBadgeIds) {
      if (map.containsKey(id)) {
        result.add(map[id]!);
      }
    }
    return result.take(4).toList();
  }

  List<ProfileBadge> badgesInCategory(BadgeCategory category) {
    if (category == BadgeCategory.all) return badges;
    return badges.where((b) => b.category == category).toList();
  }

  BadgeCategoryStats listedBadgeStats(BadgeCategory category) {
    final listed = badgesInCategory(category);
    return BadgeCategoryStats(
      total: listed.length,
      unlocked: listed.where((b) => b.isUnlocked).length,
    );
  }

  BadgeCategoryStats badgeCollectionStats(BadgeCategory category) {
    final listed = listedBadgeStats(category);
    var total = listed.total;
    var unlocked = listed.unlocked;
    for (final extra in badgeCatalogExtras) {
      if (category == BadgeCategory.all || extra.category == category) {
        total += extra.total;
        unlocked += extra.unlocked;
      }
    }
    return BadgeCategoryStats(total: total, unlocked: unlocked);
  }

  ProfileBadge? badgeById(String id) {
    for (final badge in badges) {
      if (badge.id == id) return badge;
    }
    return null;
  }

  /// Dynamically selects the closest locked badge with active progress so
  /// home unlock cards work for any server-assigned badge IDs.
  ProfileBadge? get almostUnlockedBadge {
    ProfileBadge? best;
    for (final badge in badges) {
      if (badge.isUnlocked || !badge.hasProgress) continue;
      if (best == null || badge.progressRatio > best.progressRatio) {
        best = badge;
      }
    }
    if (best != null) return best;
    final legacy = badgeById(ProfileRepository.jawaTengahExplorerBadgeId);
    if (legacy != null && legacy.hasProgress) return legacy;
    return null;
  }

  ProfileState copyWith({
    UserProfile? userProfile,
    List<ProfileBadge>? badges,
    List<BadgeCatalogExtra>? badgeCatalogExtras,
    List<ProfilePhoto>? photos,
    List<FollowerUser>? followers,
    List<FollowerUser>? following,
    List<VisitedDestinationItem>? destinations,
    BadgeCategory? selectedBadgeCategory,
    String? selectedBadgeStatusFilter,
    GalleryLayoutMode? galleryLayoutMode,
    List<String>? selectedPhotoFilters,
    String? selectedSort,
    FollowTab? activeFollowTab,
    String? searchQuery,
    List<String>? selectedBadgeIds,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    String? usernameError,
  }) {
    return ProfileState(
      userProfile: userProfile ?? this.userProfile,
      badges: badges ?? this.badges,
      badgeCatalogExtras: badgeCatalogExtras ?? this.badgeCatalogExtras,
      photos: photos ?? this.photos,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      destinations: destinations ?? this.destinations,
      selectedBadgeCategory:
          selectedBadgeCategory ?? this.selectedBadgeCategory,
      selectedBadgeStatusFilter:
          selectedBadgeStatusFilter ?? this.selectedBadgeStatusFilter,
      galleryLayoutMode: galleryLayoutMode ?? this.galleryLayoutMode,
      selectedPhotoFilters: selectedPhotoFilters ?? this.selectedPhotoFilters,
      selectedSort: selectedSort ?? this.selectedSort,
      activeFollowTab: activeFollowTab ?? this.activeFollowTab,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedBadgeIds: selectedBadgeIds ?? this.selectedBadgeIds,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
      usernameError: usernameError,
    );
  }
}

class ProfileViewModel extends Notifier<ProfileState> {
  late ProfileRepository _repository;

  @override
  ProfileState build() {
    _repository = ref.watch(profileRepositoryProvider);
    _applySession(ref.read(sessionProvider).value);
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final session = next.value;
      if (session == null) return;
      final prevSession = previous?.value;
      final wasSignedIn = prevSession?.isLoggedIn ?? false;
      final accountChanged =
          wasSignedIn &&
          session.isLoggedIn &&
          ((prevSession?.userId != null &&
                  session.userId != null &&
                  prevSession!.userId != session.userId) ||
              (prevSession?.accessToken != null &&
                  session.accessToken != null &&
                  prevSession!.accessToken != session.accessToken) ||
              (prevSession?.userEmail != null &&
                  session.userEmail != null &&
                  prevSession!.userEmail != session.userEmail));
      if ((wasSignedIn && !session.isLoggedIn) ||
          (!wasSignedIn && session.isLoggedIn) ||
          accountChanged) {
        ref.invalidate(contributorViewModelProvider);
        ref.invalidate(adminCurationViewModelProvider);
      }
      if ((wasSignedIn && !session.isLoggedIn) || accountChanged) {
        _repository.clearServerData();
        state = state.copyWith(
          photos: _repository.getPhotos(),
          destinations: _repository.getVisitedDestinations(),
          selectedBadgeIds: ProfileState.initialSelectedBadgeIds,
        );
      }
      _applySession(session);
      state = state.copyWith(userProfile: _repository.getUserProfile());
    });
    _listenFollowSession();
    // Server badges (after sync or a check-in) replace the sample ones.
    ref.listen<List<ProfileBadge>?>(serverBadgesProvider, (previous, next) {
      state = state.copyWith(badges: _allBadges());
    });
    return ProfileState(
      userProfile: _repository.getUserProfile(),
      selectedBadgeIds: ProfileState.initialSelectedBadgeIds,
      badges: _allBadges(),
      badgeCatalogExtras: _repository.getBadgeCatalogExtras(),
      photos: _repository.getPhotos(),
      followers: _repository.getFollowers(),
      following: _repository.getFollowing(),
      destinations: _repository.getVisitedDestinations(),
    );
  }

  List<ProfileBadge> _allBadges() {
    final streak = ref
        .read(streakRepositoryProvider)
        .getStreak(today: ref.read(streakClockProvider)());
    final journey = ref.read(journeyRepositoryProvider).getJourney();
    final base = ref.read(serverBadgesProvider) ?? _repository.getBadges();
    return List.unmodifiable([
      ...base,
      ...ProgressBadges.streak(streak),
      ...ProgressBadges.distance(
        milestones: journey.milestones,
        totalKm: _repository.getUserProfile().distanceKm,
      ),
    ]);
  }

  void _applySession(UserSession? session) {
    if (session == null) return;
    _repository.applySessionIdentity(
      userId: session.userId,
      name: session.userName,
      email: session.userEmail,
      role: session.userRole,
    );
  }

  bool get _isSignedIn {
    final session = ref.read(sessionProvider).value;
    return session != null && session.isLoggedIn && session.hasAccessToken;
  }

  AccountRemoteRepository get _remote =>
      ref.read(accountRemoteRepositoryProvider);

  static const String _serverBadgePrefix = 'server-badge-';

  static List<String> _localBadgeIds(List<String> serverIds) => [
    for (final id in serverIds) '$_serverBadgePrefix$id',
  ];

  void applyRemoteProfile(RemoteProfile remote) {
    _repository.applyRemoteProfile(remote);
    state = state.copyWith(
      userProfile: _repository.getUserProfile(),
      selectedBadgeIds: _localBadgeIds(remote.featuredBadgeIds),
    );
  }

  /// Signed in: loads the gallery from GET /api/me/photos.
  Future<bool> refreshServerPhotos() async {
    if (!_isSignedIn) return false;
    try {
      final photos = await _remote.fetchPhotos();
      if (!ref.mounted) return false;
      _repository.applyServerPhotos(photos);
      state = state.copyWith(
        userProfile: _repository.getUserProfile(),
        photos: _repository.getPhotos(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Signed in: loads the places checked in at, for the passport list and
  /// the journey timeline.
  Future<void> refreshServerDestinations() async {
    if (!_isSignedIn) return;
    try {
      final destinations = await _remote.fetchVisitedDestinations();
      if (!ref.mounted) return;
      _repository.applyServerDestinations(destinations);
      state = state.copyWith(
        destinations: _repository.getVisitedDestinations(),
      );
    } catch (_) {
      // Offline: keep the list already shown.
    }
  }

  /// Badges that may be featured: signed in, only the user's server badges
  /// (the sheet keeps the unlocked ones); offline, every local badge.
  List<ProfileBadge> selectableFeaturedBadges() {
    if (_isSignedIn && ref.read(serverBadgesProvider) != null) {
      return state.badges
          .where((b) => b.id.startsWith(_serverBadgePrefix))
          .toList();
    }
    return state.badges;
  }

  /// Saves the featured badges; signed in through PUT me/badges/featured.
  Future<bool> saveFeaturedBadges(List<String> ids) async {
    final selected = ids.take(4).toList();
    if (!_isSignedIn || ref.read(serverBadgesProvider) == null) {
      updateSelectedBadgeIds(selected);
      return true;
    }
    final serverIds = [
      for (final id in selected)
        if (id.startsWith(_serverBadgePrefix))
          id.substring(_serverBadgePrefix.length),
    ];
    try {
      final remote = await _remote.setFeaturedBadges(serverIds);
      if (!ref.mounted) return false;
      applyRemoteProfile(remote);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(errorMessage: 'Gagal menyimpan lencana terpilih');
      return false;
    }
  }

  Future<void> logout() async {
    _repository.clearServerData();
    ref.invalidate(contributorViewModelProvider);
    ref.invalidate(adminCurationViewModelProvider);
    await ref.read(sessionProvider.notifier).signOut();
    ref.read(homeViewModelProvider.notifier).setNavIndex(0);
  }

  /// Permanently deletes the signed-in user's account via `DELETE /api/me`.
  /// Returns `null` on success, or the server/network error message on failure.
  Future<String?> deleteAccount({required String password}) async {
    if (!_isSignedIn) {
      return 'Masuk dulu untuk menghapus akun.';
    }
    try {
      await _remote.deleteAccount(password: password);
      if (!ref.mounted) return null;
      ref.read(apiClientProvider).setAuthToken(null);
      await ref.read(sessionProvider.notifier).signOut();
      if (!ref.mounted) return null;
      ref.read(homeViewModelProvider.notifier).setNavIndex(0);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal menghapus akun. Periksa koneksi internet kamu.';
    }
  }

  void refreshData() {
    state = state.copyWith(
      userProfile: _repository.getUserProfile(),
      badges: _allBadges(),
      photos: _repository.getPhotos(),
      followers: _repository.getFollowers(),
      following: _repository.getFollowing(),
      destinations: _repository.getVisitedDestinations(),
    );
  }

  static String? _newLocalImage(String updated, String current) {
    if (updated == current || updated.trim().isEmpty) return null;
    if (AppImagePath.isNetwork(updated) || AppImagePath.isAsset(updated)) {
      return null;
    }
    return updated;
  }

  /// Signed in: saves name, username, bio, phone and domicile with
  /// PUT me/profile and uploads a newly picked avatar / cover.
  Future<bool> _updateProfileOnServer(UserProfile updated) async {
    final current = _repository.getUserProfile();
    final avatarFile = _newLocalImage(updated.avatarPath, current.avatarPath);
    final coverFile = _newLocalImage(updated.coverPath, current.coverPath);
    try {
      var remote = await _remote.updateProfile(
        name: updated.name,
        username: updated.username,
        bio: updated.bio,
        phone: updated.phone,
        domicile: updated.domicile,
      );
      if (!ref.mounted) return false;
      applyRemoteProfile(remote);
      await ref.read(sessionProvider.notifier).updateUserName(remote.name);
      if (avatarFile != null) {
        remote = await _remote.uploadAvatar(filePath: avatarFile);
        if (!ref.mounted) return false;
        applyRemoteProfile(remote);
      }
      if (coverFile != null) {
        remote = await _remote.uploadCover(filePath: coverFile);
        if (!ref.mounted) return false;
        applyRemoteProfile(remote);
      }
      if (!ref.mounted) return false;
      state = state.copyWith(
        userProfile: _repository.getUserProfile(),
        isLoading: false,
        isSuccess: true,
      );
      return true;
    } on ApiException catch (e) {
      String? usernameError;
      if (e.statusCode == 422) {
        final errors = e.errors;
        if (errors is Map && errors['username'] != null) {
          final raw = errors['username'];
          if (raw is List && raw.isNotEmpty) {
            usernameError = raw.first.toString();
          } else if (raw != null) {
            usernameError = raw.toString();
          }
        } else if (e.message.toLowerCase().contains('username')) {
          usernameError = e.message;
        }
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
        usernameError: usernameError,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal memperbarui profil',
      );
      return false;
    }
  }

  Future<bool> updateProfile(UserProfile updated) async {
    state = state.copyWith(
      isLoading: true,
      isSuccess: false,
      errorMessage: null,
    );
    if (_isSignedIn) return _updateProfileOnServer(updated);
    try {
      final success = await _repository.updateUserProfile(updated);
      if (success) {
        state = state.copyWith(
          userProfile: _repository.getUserProfile(),
          isLoading: false,
          isSuccess: true,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Gagal memperbarui profil',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  /// Deletes the user's custom avatar (`DELETE /api/me/avatar` when signed in)
  /// and resets [UserProfile.avatarPath] to [UserProfile.neutralAvatarPath].
  Future<bool> deleteAvatar() async {
    state = state.copyWith(
      isLoading: true,
      isSuccess: false,
      errorMessage: null,
    );
    if (_isSignedIn) {
      try {
        final remote = await _remote.deleteAvatar();
        if (!ref.mounted) return false;
        applyRemoteProfile(remote);
        state = state.copyWith(
          userProfile: _repository.getUserProfile(),
          isLoading: false,
          isSuccess: true,
        );
        return true;
      } on ApiException catch (e) {
        if (!ref.mounted) return false;
        state = state.copyWith(isLoading: false, errorMessage: e.message);
        return false;
      } catch (_) {
        if (!ref.mounted) return false;
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Gagal menghapus foto profil',
        );
        return false;
      }
    }
    try {
      final current = _repository.getUserProfile();
      await _repository.updateUserProfile(
        current.copyWith(avatarPath: UserProfile.neutralAvatarPath),
      );
      if (!ref.mounted) return false;
      state = state.copyWith(
        userProfile: _repository.getUserProfile(),
        isLoading: false,
        isSuccess: true,
      );
      return true;
    } catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (newPassword != confirmPassword) {
      state = state.copyWith(errorMessage: 'Konfirmasi kata sandi tidak cocok');
      return false;
    }

    state = state.copyWith(
      isLoading: true,
      isSuccess: false,
      errorMessage: null,
    );
    if (_isSignedIn) {
      return _changePasswordOnServer(currentPassword, newPassword);
    }
    state = state.copyWith(
      isLoading: false,
      errorMessage: 'Masuk dulu untuk mengubah kata sandi.',
    );
    return false;
  }

  Future<bool> _changePasswordOnServer(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (!ref.mounted) return true;
      state = state.copyWith(isLoading: false, isSuccess: true);
      return true;
    } on ApiException catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Tidak dapat terhubung ke server. Coba lagi.',
      );
      return false;
    }
  }

  void setGalleryLayoutMode(GalleryLayoutMode mode) {
    state = state.copyWith(galleryLayoutMode: mode);
  }

  void setSelectedBadgeCategory(BadgeCategory category) {
    state = state.copyWith(selectedBadgeCategory: category);
  }

  void setSelectedBadgeStatusFilter(String status) {
    state = state.copyWith(selectedBadgeStatusFilter: status);
  }

  void setSelectedPhotoFilters(List<String> filters) {
    state = state.copyWith(selectedPhotoFilters: filters);
  }

  List<ProfilePhoto> _applySort(List<ProfilePhoto> source, String sort) {
    final sortedPhotos = List<ProfilePhoto>.from(source);
    if (sort == 'Terpopuler' || sort == 'Paling Disukai') {
      sortedPhotos.sort((a, b) => b.likesCount.compareTo(a.likesCount));
    } else if (sort == 'Terlama') {
      return sortedPhotos.reversed.toList();
    }
    return sortedPhotos;
  }

  void setSelectedSort(String sort) {
    final sortedPhotos = _applySort(_repository.getPhotos(), sort);
    state = state.copyWith(selectedSort: sort, photos: sortedPhotos);
  }

  Future<void> togglePhotoLike(String photoId) async {
    _repository.togglePhotoLike(photoId);
    state = state.copyWith(
      photos: _applySort(_repository.getPhotos(), state.selectedSort),
    );
    if (!_isSignedIn || int.tryParse(photoId) == null) return;
    try {
      final result = await _remote.togglePhotoLike(photoId);
      if (!ref.mounted) return;
      final photos = _repository.getPhotos().map((p) {
        if (p.id != photoId) return p;
        return p.copyWith(
          isLikedByUser: result.isLiked,
          likesCount: result.likesCount,
        );
      }).toList();
      _repository.applyServerPhotos(photos);
      state = state.copyWith(
        photos: _applySort(_repository.getPhotos(), state.selectedSort),
      );
    } catch (_) {
      if (!ref.mounted) return;
      _repository.togglePhotoLike(photoId);
      state = state.copyWith(
        photos: _applySort(_repository.getPhotos(), state.selectedSort),
        errorMessage: 'Gagal menyinkronkan suka foto',
      );
    }
  }

  void setFollowTab(FollowTab tab) {
    state = state.copyWith(activeFollowTab: tab);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  bool get _hasServerSession {
    final session = ref.read(sessionProvider).value;
    return session != null &&
        session.isLoggedIn &&
        session.hasAccessToken &&
        session.userId != null;
  }

  /// Signed in: follow lists come from the server; signed out: sample lists.
  void _listenFollowSession() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasOnline = previous?.value?.hasAccessToken ?? false;
      final isOnline = next.value?.hasAccessToken ?? false;
      if (isOnline && !wasOnline) {
        Future.microtask(loadFollowLists);
      } else if (!isOnline && wasOnline) {
        _repository.clearServerFollowLists();
        _emitFollowLists();
      }
    });
    if (_hasServerSession) Future.microtask(loadFollowLists);
  }

  void _emitFollowLists() {
    state = state.copyWith(
      userProfile: _repository.getUserProfile(),
      followers: _repository.getFollowers(),
      following: _repository.getFollowing(),
    );
  }

  /// Loads the signed-in user's followers and following from the server;
  /// keeps the current lists when offline.
  Future<void> loadFollowLists() async {
    if (!_hasServerSession) return;
    final myId = ref.read(sessionProvider).value!.userId!;
    final remote = ref.read(feedsRemoteRepositoryProvider);
    final version = _followVersion;
    try {
      final (followers, following) = await (
        remote.fetchFollowers(myId),
        remote.fetchFollowing(myId),
      ).wait;
      // A follow change made meanwhile is newer than this response.
      if (!ref.mounted || version != _followVersion) return;
      _repository.setServerFollowLists(
        followers: followers,
        following: following,
      );
      _emitFollowLists();
    } catch (_) {
      // Offline or server error: keep the current lists.
    }
  }

  /// Signed in, server travelers (numeric ids) are followed on the server:
  /// optimistic, then reconciled with is_following. The feeds follow state
  /// mirrors these lists (FeedsViewModel listens to this provider).
  void toggleFollow(String userId) {
    if (_hasServerSession && int.tryParse(userId) != null) {
      _toggleServerFollow(userId);
      return;
    }
    _repository.toggleFollow(userId);
    _emitFollowLists();
  }

  Future<void> _toggleServerFollow(String userId) async {
    final follow = !state.following.any((u) => u.id == userId);
    applyFollowState(userId, follow);
    try {
      final result = await ref
          .read(feedsRemoteRepositoryProvider)
          .toggleFollow(userId);
      if (!ref.mounted) return;
      if (result.isFollowing != follow) {
        applyFollowState(userId, result.isFollowing);
      }
    } catch (_) {
      if (ref.mounted) applyFollowState(userId, !follow);
    }
  }

  /// Counts follow changes so an older list response does not undo them.
  int _followVersion = 0;

  /// Applies a follow change (also one made through the feeds follow).
  void applyFollowState(String userId, bool isFollowing, {FollowerUser? user}) {
    _followVersion++;
    _repository.applyFollowState(userId, isFollowing, user: user);
    _emitFollowLists();
  }

  Future<void> addPhoto(ProfilePhoto photo) async {
    await _repository.addPhoto(photo);
    state = state.copyWith(
      userProfile: _repository.getUserProfile(),
      photos: _repository.getPhotos(),
    );
  }

  /// Last error of a profile action, for snackbars.
  String? get errorMessage => state.errorMessage;

  /// Signed in: profile, gallery and featured badges are saved on the server.
  bool get isServerAccount => _isSignedIn;

  /// Signed in: uploads the picked files with POST me/photos, then reloads
  /// the gallery. Returns false (with [ProfileState.errorMessage]) on error.
  Future<bool> uploadPhotos(List<String> filePaths) async {
    if (filePaths.isEmpty) return false;
    try {
      for (final path in filePaths) {
        await _remote.uploadPhoto(filePath: path);
      }
      await refreshServerPhotos();
      return true;
    } on ApiException catch (e) {
      await refreshServerPhotos();
      state = state.copyWith(errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(errorMessage: 'Gagal mengunggah foto');
      return false;
    }
  }

  Future<bool> deletePhoto(String photoId) async {
    if (_isSignedIn) {
      try {
        await _remote.deletePhoto(photoId);
        await refreshServerPhotos();
        return true;
      } on ApiException catch (e) {
        state = state.copyWith(errorMessage: e.message);
        return false;
      } catch (_) {
        state = state.copyWith(errorMessage: 'Gagal menghapus foto');
        return false;
      }
    }
    _repository.deletePhoto(photoId);
    state = state.copyWith(
      userProfile: _repository.getUserProfile(),
      photos: _repository.getPhotos(),
    );
    return true;
  }

  void updateSelectedBadgeIds(List<String> newIds) {
    state = state.copyWith(selectedBadgeIds: newIds.take(4).toList());
  }
}

final profileViewModelProvider =
    NotifierProvider<ProfileViewModel, ProfileState>(ProfileViewModel.new);
