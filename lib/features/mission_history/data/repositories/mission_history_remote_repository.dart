import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/destination_directory.dart';
import 'package:viaja_app/core/data/destination_overlay.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/core/network/server_url.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/mission_history/data/repositories/mission_history_repository.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';

/// Maps GET /api/me/mission-history. Destinations that match the local
/// catalog keep its id, photo and category.
class MissionHistoryServerMapper {
  const MissionHistoryServerMapper._();

  static const String imagePlaceholder = 'assets/images/foto_gallery_1.png';

  static int _int(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

  static double _double(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('${value ?? ''}') ?? 0;

  static String _text(Object? value) => value?.toString().trim() ?? '';

  static DateTime? _date(Object? value) =>
      DateTime.tryParse(_text(value))?.toLocal();

  static MissionHistoryCategory categoryForServer(String categoryName) {
    final name = categoryName.toLowerCase();
    if (name.contains('bahari') ||
        name.contains('pantai') ||
        name.contains('pulau') ||
        name.contains('mangrove')) {
      return MissionHistoryCategory.bahari;
    }
    if (name.contains('budaya') ||
        name.contains('candi') ||
        name.contains('sejarah') ||
        name.contains('desa')) {
      return MissionHistoryCategory.budaya;
    }
    return MissionHistoryCategory.alam;
  }

  static String _same(String url) => url;

  /// [resolveUrl] turns server file URLs into ones the phone can load.
  static CompletedMission? mission(
    Map<String, dynamic> json,
    DestinationOverlay overlay, {
    String Function(String url) resolveUrl = _same,
  }) {
    final completedAt = _date(json['completed_at']);
    if (completedAt == null) return null;

    final destination = json['destination'] is Map<String, dynamic>
        ? json['destination'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final serverDestinationId = _int(destination['id']);
    final localId = serverDestinationId > 0
        ? overlay.localIdForServerId(serverDestinationId)
        : null;
    final catalog = localId != null ? DestinationCatalog.byId(localId) : null;

    final category = destination['category'] is Map<String, dynamic>
        ? _text((destination['category'] as Map<String, dynamic>)['name'])
        : '';
    final region = [
      _text(destination['city']),
      _text(destination['province']),
    ].where((part) => part.isNotEmpty).join(', ');
    final cover = _text(destination['cover_image_url']);

    final missionId = 'srv-${_int(json['mission_id'])}';
    final title = _text(json['title']);
    final xpEarned = _int(json['xp_earned']);

    return CompletedMission(
      id: 'srv-history-${_text(json['id'])}',
      missionId: missionId,
      title: title.isEmpty ? 'Misi' : title,
      destinationId:
          localId ??
          (serverDestinationId > 0 ? 'srv-$serverDestinationId' : ''),
      destinationName: catalog?.name ?? _text(destination['name']),
      regionLabel: catalog?.location ?? region,
      category: catalog != null
          ? MockMissionHistoryRepository.categoryOf(catalog.category)
          : categoryForServer(category),
      imagePath:
          catalog?.imagePath ??
          (cover.isNotEmpty ? resolveUrl(cover) : imagePlaceholder),
      completedAt: completedAt,
      duration: Duration(seconds: _int(json['duration_seconds'])),
      distanceKm: _double(json['distance_km']),
      xpEarned: xpEarned,
      waypoints: [
        for (final item in (json['waypoints'] as List? ?? const []))
          if (item is Map<String, dynamic>)
            CompletedWaypoint(
              name: _text(item['title']),
              reachedAt: _date(item['reached_at']) ?? completedAt,
            ),
      ],
      badge: MissionBadgeCatalog.forMission(
        missionId: missionId,
        title: title,
        xpReward: xpEarned,
      ),
    );
  }
}

class MissionHistoryRemoteRepository {
  final ApiClient _client;

  MissionHistoryRemoteRepository(this._client);

  Future<List<CompletedMission>> fetch(DestinationOverlay overlay) async {
    final response = await _client.get(ApiConstants.meMissionHistory);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! List) {
      throw const FormatException('Respons riwayat misi tidak dikenali');
    }
    return [
      for (final item in data)
        if (item is Map<String, dynamic>)
          ?MissionHistoryServerMapper.mission(
            item,
            overlay,
            resolveUrl: (url) => resolveServerUrl(url, _client.baseUrl),
          ),
    ];
  }
}

final missionHistoryRemoteRepositoryProvider =
    Provider<MissionHistoryRemoteRepository>((ref) {
      return MissionHistoryRemoteRepository(ref.watch(apiClientProvider));
    });

/// Completed missions from the server for the signed-in user; null until
/// the first successful sync (the app then shows the offline sample).
class ServerMissionHistoryNotifier extends Notifier<List<CompletedMission>?> {
  @override
  List<CompletedMission>? build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) state = null;
    });
    return null;
  }

  Future<bool> refresh() async {
    try {
      final missions = await ref
          .read(missionHistoryRemoteRepositoryProvider)
          .fetch(ref.read(destinationDirectoryProvider));
      if (!ref.mounted) return false;
      state = List.unmodifiable(missions);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final serverMissionHistoryProvider =
    NotifierProvider<ServerMissionHistoryNotifier, List<CompletedMission>?>(
      ServerMissionHistoryNotifier.new,
    );
