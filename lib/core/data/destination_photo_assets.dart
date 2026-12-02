class DestinationPhotoAssets {
  const DestinationPhotoAssets._();

  static bool isBrokenLegacyStorage(String? url) {
    final trimmed = (url ?? '').trim();
    if (trimmed.isEmpty) return false;
    return trimmed.startsWith('/storage/destinations/') ||
        trimmed.endsWith('.avif');
  }

  static String resolveCover({
    String? remoteUrl,
    String? existingPath,
    String? id,
    String? slug,
    String? name,
  }) {
    final remote = (remoteUrl ?? '').trim();
    if (remote.isNotEmpty && !isBrokenLegacyStorage(remote)) {
      return remote;
    }
    final existing = (existingPath ?? '').trim();
    if (existing.isNotEmpty && !isBrokenLegacyStorage(existing)) {
      return existing;
    }
    return '';
  }
}
