import 'package:viaja_app/core/config/sample_data.dart';
import 'package:viaja_app/features/profile/domain/models/remote_profile.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/core/data/avatar_paths.dart';

class ProfileRepository {
  static const String jawaTengahExplorerBadgeId = 'penjelajah-jawa-tengah';

  /// [sampleData] defaults to [SampleData.enabled]. Without sample content
  /// the profile starts blank (no sample person, photos, followers, badges
  /// or visited places) until the server data arrives.
  ProfileRepository({bool? sampleData})
    : _sample = sampleData ?? SampleData.enabled {
    if (!_sample) {
      _userProfile = UserProfile.blank;
      _photos.clear();
      _followers.clear();
    }
  }

  final bool _sample;

  UserProfile _userProfile = UserProfile.blank;

  /// True once GET /api/me/profile was applied: counts and username then
  /// come from the server instead of the sample data.
  bool _hasServerProfile = false;

  /// Gallery of the signed-in user (GET /api/me/photos); null offline.
  List<ProfilePhoto>? _serverPhotos;
  String _currentPassword = 'ViajaDemo123';

  final List<ProfileBadge> _badges = const [];

  final List<BadgeCatalogExtra> _badgeCatalogExtras = const [];

  final List<ProfilePhoto> _photos = [];

  final List<FollowerUser> _followers = [];

  final List<VisitedDestinationItem> _destinations = const [];

  bool get hasServerProfile => _hasServerProfile;

  bool get hasServerPhotos => _serverPhotos != null;

  UserProfile getUserProfile() => _hasServerProfile
      ? _userProfile
      : _userProfile.copyWith(photosCount: _photos.length);

  void applySessionIdentity({
    String? userId,
    String? name,
    String? email,
    String? role,
  }) {
    final trimmedId = userId?.trim();
    final trimmedName = name?.trim();
    final trimmedEmail = email?.trim();
    final normalizedRole = role?.trim().toLowerCase();
    final handle = (trimmedEmail != null && trimmedEmail.contains('@'))
        ? trimmedEmail.split('@').first
        : null;
    final hasExplicitRole =
        normalizedRole != null && normalizedRole.isNotEmpty;
    final roleIsContributor =
        normalizedRole == 'contributor' || normalizedRole == 'admin';
    _userProfile = _userProfile.copyWith(
      id: (!_hasServerProfile && trimmedId != null && trimmedId.isNotEmpty)
          ? trimmedId
          : null,
      name: (trimmedName != null && trimmedName.isNotEmpty)
          ? trimmedName
          : null,
      email: (trimmedEmail != null && trimmedEmail.isNotEmpty)
          ? trimmedEmail
          : null,
      username: (!_hasServerProfile && handle != null && handle.isNotEmpty)
          ? handle
          : null,
      role: hasExplicitRole ? normalizedRole : null,
      isContributor: hasExplicitRole ? roleIsContributor : null,
    );
  }

  void applyRemoteProfile(RemoteProfile remote) {
    String? nonEmpty(String? value) =>
        (value == null || value.trim().isEmpty) ? null : value.trim();
    _userProfile = _userProfile.copyWith(
      id: nonEmpty(remote.id),
      name: nonEmpty(remote.name),
      username: nonEmpty(remote.username),
      email: nonEmpty(remote.email),
      bio: nonEmpty(remote.bio),
      phone: nonEmpty(remote.phone),
      domicile: nonEmpty(remote.domicile),
      level: remote.level > 0 ? remote.level : null,
      levelTitle: nonEmpty(remote.levelTitle),
      rankBadge: nonEmpty(remote.rankBadge),
      xp: remote.xp,
      destinationsCount: remote.destinationsCount,
      followersCount: remote.followersCount,
      followingCount: remote.followingCount,
      role: nonEmpty(remote.role)?.toLowerCase(),
      isContributor: remote.isContributor || remote.isAdmin,
      distanceKm: remote.distanceKm,
      photosCount: remote.photosCount ?? _serverPhotos?.length,
    );
    // The server is the source of truth: empty fields stay empty instead
    // of falling back to the sample values.
    const defaults = UserProfile();
    _userProfile = _userProfile.copyWith(
      bio: remote.bio ?? '',
      phone: remote.phone ?? '',
      domicile: remote.domicile ?? '',
      avatarPath: AvatarPaths.of(remote.avatarPath),
      coverPath: remote.coverPath ?? defaults.coverPath,
    );
    _hasServerProfile = true;
  }

  /// Gallery from GET /api/me/photos; the photo count follows it.
  void applyServerPhotos(List<ProfilePhoto> photos) {
    _serverPhotos = List.of(photos);
    _userProfile = _userProfile.copyWith(photosCount: photos.length);
  }

  /// Back to the sample data after signing out.
  void clearServerData() {
    _hasServerProfile = false;
    _serverPhotos = null;
    _userProfile = _sample
        ? const UserProfile(photosCount: 20)
        : UserProfile.blank;
  }

  Future<bool> updateUserProfile(UserProfile updated) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _userProfile = updated;
    return true;
  }

  Future<bool> changePassword(String currentPw, String newPw) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (currentPw != _currentPassword) {
      return false;
    }
    if (newPw.length < 8) {
      return false;
    }
    _currentPassword = newPw;
    return true;
  }

  List<ProfileBadge> getBadges() =>
      _sample ? List.unmodifiable(_badges) : const [];

  List<BadgeCatalogExtra> getBadgeCatalogExtras() =>
      List.unmodifiable(_badgeCatalogExtras);

  List<ProfilePhoto> getPhotos() {
    final server = _serverPhotos;
    if (server != null) return List.unmodifiable(server);
    _photos.removeWhere((p) => p.title == 'Borobudur Sunrise Spot');
    return List.unmodifiable(_photos);
  }

  Future<void> addPhoto(ProfilePhoto photo) async {
    _photos.insert(0, photo);
    _userProfile = _userProfile.copyWith(
      photosCount: _userProfile.photosCount + 1,
    );
  }

  void deletePhoto(String photoId) {
    final idx = _photos.indexWhere((p) => p.id == photoId);
    if (idx != -1) {
      _photos.removeAt(idx);
      _userProfile = _userProfile.copyWith(
        photosCount: (_userProfile.photosCount - 1).clamp(0, 999999),
      );
    }
  }

  void togglePhotoLike(String photoId) {
    final photos = _serverPhotos ?? _photos;
    final idx = photos.indexWhere((p) => p.id == photoId);
    if (idx != -1) {
      final photo = photos[idx];
      final newLiked = !photo.isLikedByUser;
      final newLikes = newLiked
          ? photo.likesCount + 1
          : (photo.likesCount - 1).clamp(0, 999999);
      photos[idx] = photo.copyWith(
        isLikedByUser: newLiked,
        likesCount: newLikes,
      );
    }
  }

  /// Signed in: the follow lists from the server replace the sample ones.
  List<FollowerUser>? _serverFollowers;
  List<FollowerUser>? _serverFollowing;

  bool get hasServerFollowLists => _serverFollowers != null;

  List<FollowerUser> getFollowers() {
    final server = _serverFollowers;
    if (server != null) return List.unmodifiable(server);
    return List.unmodifiable(_followers.where((u) => u.isFollower).toList());
  }

  List<FollowerUser> getFollowing() {
    final server = _serverFollowing;
    if (server != null) return List.unmodifiable(server);
    return List.unmodifiable(_followers.where((u) => u.isFollowing).toList());
  }

  void setServerFollowLists({
    required List<FollowerUser> followers,
    required List<FollowerUser> following,
  }) {
    _serverFollowers = List.of(followers);
    _serverFollowing = List.of(following);
  }

  /// Back to the sample lists (signed out).
  void clearServerFollowLists() {
    _serverFollowers = null;
    _serverFollowing = null;
  }

  /// Applies a follow change confirmed (or optimistically made) elsewhere.
  /// [user] fills the following list when the traveler is not listed yet.
  void applyFollowState(String userId, bool isFollowing, {FollowerUser? user}) {
    final followers = _serverFollowers;
    final following = _serverFollowing;
    if (followers == null || following == null) {
      final index = _followers.indexWhere((u) => u.id == userId);
      if (index != -1 && _followers[index].isFollowing != isFollowing) {
        toggleFollow(userId);
      }
      return;
    }
    final wasFollowing = following.any((u) => u.id == userId);
    for (var i = 0; i < followers.length; i++) {
      if (followers[i].id == userId) {
        followers[i] = followers[i].copyWith(isFollowing: isFollowing);
      }
    }
    if (isFollowing && !wasFollowing) {
      final known = [
        ...followers,
        ?user,
        ..._followers,
      ].where((u) => u.id == userId).firstOrNull;
      if (known != null) following.insert(0, known.copyWith(isFollowing: true));
    } else if (!isFollowing && wasFollowing) {
      following.removeWhere((u) => u.id == userId);
    }
    if (wasFollowing != isFollowing) {
      _userProfile = _userProfile.copyWith(
        followingCount: isFollowing
            ? _userProfile.followingCount + 1
            : (_userProfile.followingCount - 1).clamp(0, 999999),
      );
    }
  }

  List<VisitedDestinationItem> getVisitedDestinations() =>
      _sample ? List.unmodifiable(_destinations) : const [];

  void toggleFollow(String userId) {
    final following = _serverFollowing;
    if (following != null) {
      applyFollowState(userId, !following.any((u) => u.id == userId));
      return;
    }
    final index = _followers.indexWhere((u) => u.id == userId);
    if (index != -1) {
      final user = _followers[index];
      final newFollowing = !user.isFollowing;
      _followers[index] = user.copyWith(isFollowing: newFollowing);
      _userProfile = _userProfile.copyWith(
        followingCount: newFollowing
            ? _userProfile.followingCount + 1
            : (_userProfile.followingCount - 1).clamp(0, 999999),
      );
    }
  }
}
