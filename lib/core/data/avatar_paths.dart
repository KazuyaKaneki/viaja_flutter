/// Avatar for accounts that have not saved a profile photo.
class AvatarPaths {
  const AvatarPaths._();

  /// Neutral silhouette; never a photo of a real person.
  static const String neutral = 'assets/images/avatar_default.png';

  /// Bundled photos of a person that older builds and the server used as the
  /// avatar of an account without a photo.
  static const Set<String> _personPhotos = {
    'assets/images/profiluser.png',
    'assets/images/avatar_user.png',
    'assets/images/feeds/avatar_user.png',
    'assets/images/feeds/avatar_rakhuy_explorer.png',
    'assets/images/avatar_magelang.png',
    'assets/images/feeds/avatar_bahrul.png',
    'assets/images/feeds/avatar_farel.png',
    'assets/images/feeds/avatar_nduy.png',
    'assets/images/feeds/avatar_rudy.png',
    'assets/images/feeds/avatar_magelang.png',
  };

  /// [path] when it is a saved photo (URL or file), else the neutral avatar.
  static String of(String? path) {
    final value = path?.trim() ?? '';
    if (value.isEmpty || _personPhotos.contains(value)) return neutral;
    return value;
  }
}
