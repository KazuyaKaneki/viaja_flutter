/// Resolves server cover image paths without hardcoded destination photo fallbacks.
class DestinationPhotoAssets {
  DestinationPhotoAssets._();

  static const Map<String, String> byCatalogId = {};

  /// Returns null (no hardcoded destination photo fallbacks).
  static String? fallbackFor({String? id, String? slug, String? name}) => null;

  /// True for legacy mission paths that are not hosted publicly on the server.
  static bool isBrokenLegacyStorage(String? path) {
    final value = path?.trim().toLowerCase() ?? '';
    return value.contains('/storage/missions/') ||
        value.startsWith('storage/missions/') ||
        value.startsWith('missions/');
  }

  /// Resolves the best usable cover image path, falling back to a bundled photo
  /// whenever [remoteUrl] is empty or points to an unhosted legacy path.
  static String resolveCover({
    String? remoteUrl,
    String? existingPath,
    String? id,
    String? slug,
    String? name,
  }) {
    final trimmedRemote = remoteUrl?.trim() ?? '';
    if (trimmedRemote.isNotEmpty && !isBrokenLegacyStorage(trimmedRemote)) {
      return trimmedRemote;
    }
    final fallback = fallbackFor(id: id, slug: slug, name: name);
    if (fallback != null) return fallback;
    final trimmedExisting = existingPath?.trim() ?? '';
    if (trimmedExisting.isNotEmpty &&
        !isBrokenLegacyStorage(trimmedExisting)) {
      return trimmedExisting;
    }
    return '';
  }
}
