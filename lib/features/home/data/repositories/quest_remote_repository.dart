import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_photo_assets.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/services/exploration_regions.dart';
import 'package:viaja_app/features/home/domain/models/quest_item.dart';
import 'package:viaja_app/features/home/domain/models/region_item.dart';

/// Hub Misi quests of the signed-in user: every mission with the user's own
/// waypoint progress (GET /api/gamification/quests).
class QuestRemoteRepository {
  final ApiClient _client;

  const QuestRemoteRepository(this._client);

  /// Shown when a quest has no image of its own, or its photo fails to load.
  static const String fallbackImage =
      'assets/images/destinations/candi_borobudur.jpg';

  /// Region of quests without a destination city.
  static const String otherRegionId = 'lainnya';

  static int _readInt(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

  static int? _readIntOrNull(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}');

  static double? _readDouble(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}');

  static String? _readText(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static MissionDifficulty _difficulty(Object? value) => switch (value) {
    'medium' => MissionDifficulty.medium,
    'hard' => MissionDifficulty.hard,
    _ => MissionDifficulty.easy,
  };

  static MissionRarity? _rarity(Object? value) => switch (value) {
    'common' => MissionRarity.common,
    'rare' => MissionRarity.rare,
    'epic' => MissionRarity.epic,
    'legendary' => MissionRarity.legendary,
    _ => null,
  };

  static QuestItem parse(Map<String, dynamic> json) {
    final city = _readText(json['city']);
    final imagePath = _readText(json['image_path']);
    final rawImageUrl = _readText(json['image_url']);
    final title = _readText(json['title']) ?? 'Misi eksplorasi';
    final subtitle = _readText(json['subtitle']) ?? '';
    final usableImageUrl =
        rawImageUrl != null &&
            !DestinationPhotoAssets.isBrokenLegacyStorage(rawImageUrl)
        ? rawImageUrl
        : null;
    final resolvedAsset =
        imagePath != null && imagePath.startsWith('assets/')
        ? imagePath
        : (DestinationPhotoAssets.fallbackFor(name: subtitle) ??
              DestinationPhotoAssets.fallbackFor(name: title) ??
              fallbackImage);
    final maxProgress = _readInt(json['max_progress']);
    return QuestItem(
      id: '${json['id']}',
      title: title,
      subtitle: subtitle,
      xpReward: _readInt(json['xp_reward']),
      currentProgress: _readInt(json['current_progress']),
      maxProgress: maxProgress,
      isCompleted: json['is_completed'] == true,
      badgeRarity: _rarity(json['badge_rarity']),
      badgeTitle: _readText(json['badge_title']),
      imagePath: resolvedAsset,
      imageUrl: usableImageUrl,
      durationMinutes: _readInt(json['duration_minutes']),
      waypointCount: json['waypoint_count'] == null
          ? maxProgress
          : _readInt(json['waypoint_count']),
      difficulty: _difficulty(json['difficulty']),
      requiredLevel: _readIntOrNull(json['required_level']),
      regionId:
          _readText(json['region_id']) ??
          (city != null ? ExplorationRegions.idFor(city) : otherRegionId),
      distanceKm: _readDouble(json['distance_km']) ?? 0.0,
      destinationId: _readIntOrNull(json['destination_id']),
      latitude: _readDouble(json['latitude']),
      longitude: _readDouble(json['longitude']),
      regionName: _readText(json['region_name']),
      city: city,
    );
  }

  static const List<(List<String> keywords, List<String> regionIds, String city, String fullName)> _regionHints = [
    (['borobudur', 'magelang', 'merapi', 'setumbu', 'rhema', 'mendut', 'pawon', 'candirejo', 'bukit dagi'], ['magelang'], 'Magelang', 'Magelang, Jawa Tengah'),
    (['semarang', 'lawang sewu', 'kota lama', 'sam poo kong', 'ungaran', 'gedong songo', 'curug lawe'], ['semarang'], 'Semarang', 'Semarang, Jawa Tengah'),
    (['yogyakarta', 'jogja', 'malioboro', 'keraton', 'prambanan', 'sleman'], ['sleman', 'yogyakarta'], 'Yogyakarta', 'Yogyakarta, D.I. Yogyakarta'),
    (['dieng', 'telaga warna', 'banjarnegara', 'wonosobo'], ['banjarnegara', 'dieng'], 'Dieng', 'Dieng, Jawa Tengah'),
    (['banyuwangi', 'ijen'], ['banyuwangi'], 'Banyuwangi', 'Banyuwangi, Jawa Timur'),
    (['komodo', 'labuan bajo', 'pantai pink', 'manggarai'], ['manggarai-barat'], 'Manggarai Barat', 'Manggarai Barat, Nusa Tenggara Timur'),
    (['toba', 'samosir'], ['toba-samosir'], 'Toba Samosir', 'Toba Samosir, Sumatera Utara'),
    (['nusa penida', 'kelingking', 'klungkung'], ['klungkung'], 'Klungkung', 'Klungkung, Bali'),
    (['rinjani', 'lombok'], ['lombok-timur'], 'Lombok Timur', 'Lombok Timur, Nusa Tenggara Barat'),
    (['raja ampat', 'wayag'], ['raja-ampat'], 'Raja Ampat', 'Raja Ampat, Papua Barat Daya'),
    (['toraja', 'kete kesu'], ['toraja-utara'], 'Toraja Utara', 'Toraja Utara, Sulawesi Selatan'),
    (['bunaken', 'manado'], ['manado'], 'Manado', 'Manado, Sulawesi Utara'),
    (['wakatobi'], ['wakatobi'], 'Wakatobi', 'Wakatobi, Sulawesi Tenggara'),
    (['derawan', 'kakaban', 'berau'], ['berau'], 'Berau', 'Berau, Kalimantan Timur'),
    (['belitung', 'tanjung tinggi'], ['belitung-barat'], 'Belitung Barat', 'Belitung Barat, Kep. Bangka Belitung'),
    (['malang', 'coban rondo'], ['malang'], 'Malang', 'Malang, Jawa Timur'),
    (['semeru', 'ranu kumbolo', 'lumajang'], ['lumajang'], 'Lumajang', 'Lumajang, Jawa Timur'),
  ];

  /// Reconciles a quest's region against canonical Exploration destinations
  /// and known location keywords so typos (e.g. "semarnag") merge into the
  /// canonical city and only unlocated quests fall under "Lainnya".
  static QuestItem reconcileRegion(
    QuestItem quest, {
    required List<ExplorationDestination> destinations,
    required List<ExplorationRegion> expRegions,
    required Map<String, String> destRegionIdMap,
  }) {
    ExplorationRegion? findRegion(String id) =>
        expRegions.where((r) => r.id == id).firstOrNull;

    if (quest.destinationId != null) {
      final dest = destinations
          .where((d) => d.serverId == quest.destinationId)
          .firstOrNull;
      if (dest != null) {
        final canonicalId =
            destRegionIdMap[dest.id] ?? ExplorationRegions.regionIdOf(dest);
        if (canonicalId != otherRegionId) {
          final expRegion = findRegion(canonicalId);
          return quest.copyWith(
            regionId: expRegion?.id ?? canonicalId,
            regionName: expRegion?.name ?? quest.regionName,
            city: expRegion?.city ?? quest.city,
          );
        }
      }
    }

    // Preserve valid non-"lainnya" quest regions; only normalize typos when an
    // Exploration region already matches, and never downgrade valid server
    // regions (e.g. "manggarai-barat") to "lainnya".
    if (quest.regionId != otherRegionId) {
      final exact = findRegion(quest.regionId);
      if (exact != null) {
        return quest.copyWith(
          regionId: exact.id,
          regionName: exact.name,
          city: exact.city,
        );
      }
      return quest;
    }

    final haystack =
        '${quest.regionName ?? ''} ${quest.city ?? ''} ${quest.title} ${quest.subtitle}'
            .toLowerCase();
    for (final (keywords, candidateIds, fallbackCity, fallbackName)
        in _regionHints) {
      if (keywords.any(haystack.contains)) {
        for (final id in candidateIds) {
          final matched = findRegion(id);
          if (matched != null) {
            return quest.copyWith(
              regionId: matched.id,
              regionName: matched.name,
              city: matched.city,
            );
          }
        }
        return quest.copyWith(
          regionId: candidateIds.first,
          regionName: fallbackName,
          city: fallbackCity,
        );
      }
    }
    return quest;
  }

  /// Regions of [quests], grouped by region id; the one with most quests
  /// first, then by name, and "Lainnya" always last.
  static List<RegionItem> regionsOf(List<QuestItem> quests) {
    final counts = <String, int>{};
    final names = <String, String>{};
    final shortNames = <String, String>{};
    for (final quest in quests) {
      final id = quest.regionId;
      counts[id] = (counts[id] ?? 0) + 1;
      final fallback = id == otherRegionId ? 'Lainnya' : _titleCase(id);
      final shortName = id == otherRegionId
          ? 'Lainnya'
          : (quest.city ?? fallback);
      // Prefer a name that includes the province.
      final name = id == otherRegionId ? 'Lainnya' : (quest.regionName ?? shortName);
      if (!names.containsKey(id) ||
          (!names[id]!.contains(',') && name.contains(','))) {
        names[id] = name;
        shortNames[id] = shortName;
      }
    }
    final regions = [
      for (final id in counts.keys)
        if ((counts[id] ?? 0) > 0)
          RegionItem(
            id: id,
            name: names[id]!,
            shortName: shortNames[id]!,
            missionCount: counts[id]!,
          ),
    ];
    regions.sort((a, b) {
      if (a.id == otherRegionId && b.id != otherRegionId) return 1;
      if (b.id == otherRegionId && a.id != otherRegionId) return -1;
      final byCount = b.missionCount.compareTo(a.missionCount);
      return byCount != 0 ? byCount : a.name.compareTo(b.name);
    });
    return regions;
  }

  static String _titleCase(String id) => id
      .split('-')
      .where((part) => part.isNotEmpty)
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');

  Future<List<QuestItem>> fetch() async {
    final response = await _client.get(ApiConstants.gamificationQuests);
    final list = response is Map<String, dynamic> && response['data'] is List
        ? response['data'] as List
        : const [];
    return [
      for (final item in list.whereType<Map<String, dynamic>>()) parse(item),
    ];
  }
}

final questRemoteRepositoryProvider = Provider<QuestRemoteRepository>((ref) {
  return QuestRemoteRepository(ref.watch(apiClientProvider));
});
