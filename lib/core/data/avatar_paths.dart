/// Avatar for accounts that have not saved a profile photo.
class AvatarPaths {
  const AvatarPaths._();

  /// Neutral silhouette; never a photo of a real person.
  static const String neutral = 'assets/images/avatar_default.png';

  /// [path] when it is a saved photo (URL or file), else the neutral avatar.
  static String of(String? path) {
    final value = path?.trim() ?? '';
    if (value.isEmpty || value.startsWith('assets/images/')) return neutral;
    return value;
  }
}
