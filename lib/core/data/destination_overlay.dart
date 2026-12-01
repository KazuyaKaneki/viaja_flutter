import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_photo_assets.dart';
import 'package:viaja_app/core/data/remote_destination.dart';

class DestinationOverlay {
  final Map<String, RemoteDestination> byCatalogId;
  final List<RemoteDestination> extras;

  const DestinationOverlay({
    this.byCatalogId = const {},
    this.extras = const [],
  });

  const DestinationOverlay.empty() : byCatalogId = const {}, extras = const [];

  bool get isEmpty => byCatalogId.isEmpty && extras.isEmpty;

  RemoteDestination? forCatalogId(String catalogId) => byCatalogId[catalogId];

  int? serverIdFor(String catalogId) => byCatalogId[catalogId]?.id;

  /// Server id of any local destination id: `srv-<id>` ids or catalog ids
  /// matched to a server destination; null when the server does not know it.
  int? serverIdForLocalId(String destinationId) {
    if (destinationId.startsWith('srv-')) {
      return int.tryParse(destinationId.substring(4));
    }
    return serverIdFor(destinationId);
  }

  /// Local destination id for a server id: the catalog id when matched,
  /// `srv-<id>` for server-only destinations, null when unknown.
  String? localIdForServerId(int id) {
    for (final entry in byCatalogId.entries) {
      if (entry.value.id == id) return entry.key;
    }
    for (final remote in extras) {
      if (remote.id == id) return remote.catalogStyleId;
    }
    return null;
  }

  RemoteDestination? byServerId(int id) {
    for (final remote in byCatalogId.values) {
      if (remote.id == id) return remote;
    }
    for (final remote in extras) {
      if (remote.id == id) return remote;
    }
    return null;
  }

  CatalogDestination apply(CatalogDestination catalog) {
    final remote = byCatalogId[catalog.id];
    if (remote == null) return catalog;
    var result = catalog;
    if (remote.name.isNotEmpty) {
      result = result.copyWith(name: remote.name);
    }
    if (remote.city != null || remote.province != null) {
      result = result.copyWith(location: remote.locationLabel);
    }
    if (remote.categoryName.isNotEmpty) {
      result = result.copyWith(category: remote.categoryName);
    }
    if (remote.hasCoordinates) {
      result = result.copyWith(
        latitude: remote.latitude,
        longitude: remote.longitude,
        xpReward: remote.xpReward,
      );
    }
    final resolvedImage = DestinationPhotoAssets.resolveCover(
      remoteUrl: remote.coverImageUrl,
      existingPath: result.imagePath,
      id: catalog.id,
      slug: remote.slug,
      name: remote.name,
    );
    if (resolvedImage.isNotEmpty) {
      result = result.copyWith(imagePath: resolvedImage);
    }
    if (remote.hasReviewStats) {
      result = result.copyWith(
        rating: remote.rating ?? 0,
        reviewCount: remote.reviewCount,
      );
    }
    final info = remote.info;
    if (info != null) {
      result = result.copyWith(
        info: info,
        openingHours: info.hoursText(DateTime.now()),
        ticketPrice: info.ticketSummary,
        ticketPriceValue: info.ticketPriceMin,
      );
    }
    return result;
  }

  static String normalizeName(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static DestinationOverlay build(
    List<RemoteDestination> remote, {
    List<CatalogDestination> catalog = DestinationCatalog.all,
  }) {
    final usable = remote
        .where((d) => d.hasCoordinates && d.name.isNotEmpty)
        .toList();
    final matched = <String, RemoteDestination>{};
    final used = <int>{};

    // A server slug equal to the catalog id is the reliable link; names are
    // only a fallback for servers that do not send slugs yet.
    for (final entry in catalog) {
      for (final candidate in usable) {
        final slug = candidate.slug?.trim().toLowerCase();
        if (slug == entry.id && !used.contains(candidate.id)) {
          matched[entry.id] = candidate;
          used.add(candidate.id);
          break;
        }
      }
    }

    for (final entry in catalog) {
      if (matched.containsKey(entry.id)) continue;
      final key = normalizeName(entry.name);
      RemoteDestination? match;
      for (final candidate in usable) {
        final slug = candidate.slug?.trim();
        if (slug != null && slug.isNotEmpty && slug.toLowerCase() != entry.id) {
          continue;
        }
        if (!used.contains(candidate.id) &&
            normalizeName(candidate.name) == key) {
          match = candidate;
          break;
        }
      }
      if (match == null) {
        for (final candidate in usable) {
          if (used.contains(candidate.id)) continue;
          final slug = candidate.slug?.trim();
          if (slug != null &&
              slug.isNotEmpty &&
              slug.toLowerCase() != entry.id) {
            continue;
          }
          final other = normalizeName(candidate.name);
          if (other.length >= 6 &&
              key.length >= 6 &&
              (key.startsWith(other) || other.startsWith(key))) {
            match = candidate;
            break;
          }
        }
      }
      if (match != null) {
        matched[entry.id] = match;
        used.add(match.id);
      }
    }

    return DestinationOverlay(
      byCatalogId: Map.unmodifiable(matched),
      extras: List.unmodifiable(
        usable.where((d) => !used.contains(d.id)).toList(),
      ),
    );
  }
}
