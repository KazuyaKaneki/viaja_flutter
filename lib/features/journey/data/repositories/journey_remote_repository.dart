import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/network/api_client.dart';
import 'package:viaja_app/core/network/api_constants.dart';
import 'package:viaja_app/features/auth/domain/models/user_session.dart';
import 'package:viaja_app/features/auth/presentation/view_models/session_view_model.dart';

class ServerJourneyDay {
  final DateTime date;
  final double km;

  const ServerJourneyDay({required this.date, required this.km});
}

/// GET /api/gamification/journey: distance between consecutive check-ins.
class ServerJourney {
  final double totalKm;
  final double monthlyKm;
  final List<ServerJourneyDay> lastSevenDays;
  final int checkInsCount;
  final int destinationsVisited;
  final int completedMissions;

  /// Distinct provinces of the check-in and visited destinations; null
  /// when the server does not send it yet.
  final int? provincesExplored;

  const ServerJourney({
    required this.totalKm,
    required this.monthlyKm,
    required this.lastSevenDays,
    required this.checkInsCount,
    required this.destinationsVisited,
    required this.completedMissions,
    this.provincesExplored,
  });

  static double _readDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int _readInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  factory ServerJourney.fromJson(Map<String, dynamic> json) {
    final days = <ServerJourneyDay>[];
    for (final item in (json['last_7_days'] as List? ?? const [])) {
      if (item is! Map<String, dynamic>) continue;
      final date = DateTime.tryParse(item['date']?.toString() ?? '');
      if (date == null) continue;
      days.add(
        ServerJourneyDay(
          date: DateTime(date.year, date.month, date.day),
          km: _readDouble(item['km']),
        ),
      );
    }
    return ServerJourney(
      totalKm: _readDouble(json['total_km']),
      monthlyKm: _readDouble(json['monthly_km']),
      lastSevenDays: List.unmodifiable(days),
      checkInsCount: _readInt(json['check_ins_count']),
      destinationsVisited: _readInt(json['destinations_visited']),
      completedMissions: _readInt(json['completed_missions']),
      provincesExplored: json.containsKey('provinces_explored')
          ? _readInt(json['provinces_explored'])
          : null,
    );
  }
}

class JourneyRemoteRepository {
  final ApiClient _client;

  JourneyRemoteRepository(this._client);

  Future<ServerJourney> fetch() async {
    final response = await _client.get(ApiConstants.gamificationJourney);
    final data = response is Map<String, dynamic> ? response['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons jarak tempuh tidak dikenali');
    }
    return ServerJourney.fromJson(data);
  }
}

final journeyRemoteRepositoryProvider = Provider<JourneyRemoteRepository>((
  ref,
) {
  return JourneyRemoteRepository(ref.watch(apiClientProvider));
});

/// Journey stats from the server for the signed-in user; null until the
/// first successful sync (the app then shows the offline sample).
class ServerJourneyNotifier extends Notifier<ServerJourney?> {
  @override
  ServerJourney? build() {
    ref.listen<AsyncValue<UserSession>>(sessionProvider, (previous, next) {
      final wasSignedIn = previous?.value?.isLoggedIn ?? false;
      final isSignedIn = next.value?.isLoggedIn ?? false;
      if (wasSignedIn && !isSignedIn) state = null;
    });
    return null;
  }

  Future<bool> refresh() async {
    try {
      final data = await ref.read(journeyRemoteRepositoryProvider).fetch();
      if (!ref.mounted) return false;
      state = data;
      return true;
    } catch (_) {
      return false;
    }
  }
}

final serverJourneyProvider =
    NotifierProvider<ServerJourneyNotifier, ServerJourney?>(
      ServerJourneyNotifier.new,
    );
