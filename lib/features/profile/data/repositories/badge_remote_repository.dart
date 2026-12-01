import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

/// Category badges from GET /api/me/badges: a badge opens after check-ins
/// at enough destinations of its category; the server gives its XP.
class BadgeRemoteRepository {
  final ApiClient _client;

  const BadgeRemoteRepository(this._client);

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Ags',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Server category key => (app category, icon).
  static const Map<String, (BadgeCategory, String)> _visuals = {
    'mission': (BadgeCategory.mission, 'flag'),
    'unesco': (BadgeCategory.unesco, 'museum'),
    'heritage': (BadgeCategory.unesco, 'museum'),
    'mountain_peak': (BadgeCategory.volcanic, 'mountain'),
    'geothermal': (BadgeCategory.volcanic, 'fire'),
    'maritime': (BadgeCategory.marine, 'water'),
    'island_hopper': (BadgeCategory.marine, 'island'),
    'mangrove': (BadgeCategory.marine, 'leaf'),
    'waterfall': (BadgeCategory.regional, 'mountain_lake'),
    'jungle': (BadgeCategory.regional, 'forest'),
    'wildlife': (BadgeCategory.regional, 'forest'),
    'savanna': (BadgeCategory.regional, 'map'),
    'agrotourism': (BadgeCategory.regional, 'leaf'),
    'culinary': (BadgeCategory.regional, 'star'),
    'culture': (BadgeCategory.regional, 'pin'),
    'cave': (BadgeCategory.regional, 'route'),
  };

  static int _readInt(Object? value) =>
      value is num ? value.toInt() : int.tryParse('${value ?? ''}') ?? 0;

  static BadgeDifficulty _difficulty(Object? value) => switch (value) {
    'easy' => BadgeDifficulty.easy,
    'hard' => BadgeDifficulty.hard,
    _ => BadgeDifficulty.medium,
  };

  static String _date(Object? value) {
    final date = DateTime.tryParse('${value ?? ''}')?.toLocal();
    if (date == null) return '-';
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  static ProfileBadge parse(Map<String, dynamic> json) {
    final visual =
        _visuals[json['category']] ?? (BadgeCategory.regional, 'star');
    final isUnlocked = json['is_unlocked'] == true;
    final requirement = json['requirement']?.toString() ?? '';
    return ProfileBadge(
      id: 'server-badge-${json['id']}',
      name: json['name']?.toString() ?? 'Lencana',
      subtitle: json['subtitle']?.toString() ?? '',
      location: json['location']?.toString() ?? 'Indonesia',
      description: json['description']?.toString().isNotEmpty == true
          ? json['description'].toString()
          : requirement,
      category: visual.$1,
      xpReward: _readInt(json['xp_reward']),
      isUnlocked: isUnlocked,
      isNew: json['is_new'] == true,
      difficulty: _difficulty(json['difficulty']),
      completionDate: isUnlocked ? _date(json['unlocked_at']) : '-',
      collectorsCount: 0,
      collectorsRatio: 0,
      collectorInitials: const [],
      verificationMethod:
          json['verification_method']?.toString() ?? 'Check-in GPS',
      requirements: [
        if (requirement.isNotEmpty)
          BadgeRequirementItem(title: requirement, isCompleted: isUnlocked),
      ],
      iconKey: visual.$2,
      progressCurrent: _readInt(json['progress_current']),
      progressTarget: _readInt(json['progress_target']),
      progressUnit: json['category'] == 'mission' ? 'misi' : 'destinasi',
    );
  }

  Future<List<ProfileBadge>> fetch() async {
    final response = await _client.get(ApiConstants.meBadges);
    final list = response is Map<String, dynamic> && response['data'] is List
        ? response['data'] as List
        : const [];
    return [
      for (final item in list.whereType<Map<String, dynamic>>()) parse(item),
    ];
  }

  Future<List<ProfileBadge>> fetchMissionBadges() async {
    final response = await _client.get(
      ApiConstants.badges,
      queryParameters: const {'category': 'mission', 'per_page': 100},
    );
    final data = response is Map<String, dynamic> ? response['data'] : null;
    final list = data is Map<String, dynamic> && data['data'] is List
        ? data['data'] as List
        : (data is List ? data : const []);
    return [
      for (final item in list.whereType<Map<String, dynamic>>()) parse(item),
    ];
  }
}

final badgeRemoteRepositoryProvider = Provider<BadgeRemoteRepository>((ref) {
  return BadgeRemoteRepository(ref.watch(apiClientProvider));
});

/// Category badges of the signed-in user; null until the first successful
/// sync (the profile then shows its sample badges).
class ServerBadgesNotifier extends Notifier<List<ProfileBadge>?> {
  @override
  List<ProfileBadge>? build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) state = null;
    });
    return null;
  }

  Future<bool> refresh() async {
    try {
      final badges = await ref.read(badgeRemoteRepositoryProvider).fetch();
      if (!ref.mounted) return false;
      state = List.unmodifiable(badges);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final serverBadgesProvider =
    NotifierProvider<ServerBadgesNotifier, List<ProfileBadge>?>(
      ServerBadgesNotifier.new,
    );
