import 'package:viaja_app/features/journey/data/repositories/journey_remote_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/exploration/domain/utils/haversine_distance_calculator.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_providers.dart';
import 'package:viaja_app/features/journey/data/repositories/journey_repository.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:viaja_app/features/search/presentation/view_models/search_view_model.dart';

const List<String> journeyWeekdayLabels = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

final journeyClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

class JourneyViewModel extends Notifier<JourneyState> {
  @override
  JourneyState build() {
    final repository = ref.watch(journeyRepositoryProvider);
    final profile = ref.watch(
      profileViewModelProvider.select((state) => state.userProfile),
    );
    final visited = ref.watch(
      profileViewModelProvider.select((state) => state.destinations),
    );
    final liveCheckIns = ref.watch(checkedInDestinationsProvider);
    final now = ref.watch(journeyClockProvider)();
    final data = repository.getJourney();
    final server = ref.watch(serverJourneyProvider);

    final visits = _buildVisits(
      repository: repository,
      data: data,
      visited: visited,
      liveCheckIns: liveCheckIns,
    );

    if (server != null) {
      // Server totals already include today's check-ins.
      return JourneyState(
        totalDistanceKm: server.totalKm,
        destinationsVisited: server.destinationsVisited,
        provincesExplored: server.provincesExplored ?? _countProvinces(visits),
        checkIns: server.checkInsCount,
        completedMissions: server.completedMissions,
        monthlyDistanceKm: server.monthlyKm,
        weekDays: _buildServerWeek(now, server.lastSevenDays),
        visits: visits,
        milestones: data.milestones,
        comparisons: data.comparisons,
      );
    }

    return JourneyState(
      totalDistanceKm: profile.distanceKm,
      destinationsVisited: profile.destinationsCount,
      provincesExplored: _countProvinces(visits),
      checkIns: data.recordedCheckIns + liveCheckIns.length,
      completedMissions: data.completedMissions,
      monthlyDistanceKm: data.monthlyDistanceKm,
      weekDays: _buildWeek(now, data.lastSevenDaysKm),
      visits: visits,
      milestones: data.milestones,
      comparisons: data.comparisons,
    );
  }

  /// The last 7 days ending today; days missing from the server count as 0.
  static List<JourneyDayDistance> _buildServerWeek(
    DateTime now,
    List<ServerJourneyDay> days,
  ) {
    final kmByDate = {for (final day in days) day.date: day.km};
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final date = DateTime(today.year, today.month, today.day - (6 - i));
      return JourneyDayDistance(
        date: date,
        label: journeyWeekdayLabels[date.weekday - 1],
        km: kmByDate[date] ?? 0,
        isToday: i == 6,
      );
    });
  }

  static List<JourneyDayDistance> _buildWeek(
    DateTime now,
    List<double> distances,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final count = distances.length;
    return List.generate(count, (i) {
      final date = DateTime(
        today.year,
        today.month,
        today.day - (count - 1 - i),
      );
      return JourneyDayDistance(
        date: date,
        label: journeyWeekdayLabels[date.weekday - 1],
        km: distances[i],
        isToday: i == count - 1,
      );
    });
  }

  List<JourneyVisit> _buildVisits({
    required JourneyRepository repository,
    required JourneyData data,
    required List<VisitedDestinationItem> visited,
    required Map<String, String> liveCheckIns,
  }) {
    final visits = <JourneyVisit>[];
    final seenIds = <String>{};

    for (final entry in liveCheckIns.entries) {
      final catalog = DestinationCatalog.byId(entry.key);
      if (catalog == null) continue;
      seenIds.add(catalog.id);
      visits.add(
        JourneyVisit(
          key: catalog.id,
          name: catalog.name,
          location: catalog.location,
          dateLabel: 'Hari ini · ${entry.value}',
          category: catalog.category,
          imagePath: catalog.imagePath,
          destinationId: catalog.id,
          distanceFromUserKm: _distance(
            data,
            catalog.latitude,
            catalog.longitude,
          ),
          target: _targetFor(catalog.id),
        ),
      );
    }

    for (final item in visited) {
      final place = repository.placeFor(item.name);
      final id = place?.catalogId;
      if (id != null && seenIds.contains(id)) continue;
      if (id != null) seenIds.add(id);
      visits.add(
        JourneyVisit(
          key: id ?? _slug(item.name),
          name: item.name,
          location: item.region,
          dateLabel: item.date,
          category: item.category,
          imagePath: item.imagePath,
          destinationId: id,
          distanceFromUserKm: place == null
              ? 0
              : _distance(data, place.latitude, place.longitude),
          target: _targetFor(id),
        ),
      );
    }
    return List.unmodifiable(visits);
  }

  JourneyVisitTarget _targetFor(String? destinationId) {
    if (destinationId == null) return JourneyVisitTarget.exploration;
    final found = ref
        .read(searchRepositoryProvider)
        .findDestination(destinationId);
    return found == null
        ? JourneyVisitTarget.exploration
        : JourneyVisitTarget.detail;
  }

  static double _distance(JourneyData data, double latitude, double longitude) {
    return HaversineDistanceCalculator.calculateDistanceKm(
      data.originLatitude,
      data.originLongitude,
      latitude,
      longitude,
    );
  }

  static int _countProvinces(List<JourneyVisit> visits) {
    final provinces = <String>{};
    for (final visit in visits) {
      final parts = visit.location.split(',');
      final province = parts.last.trim();
      if (province.isNotEmpty) provinces.add(province.toLowerCase());
    }
    return provinces.length;
  }

  static String _slug(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
}

final journeyViewModelProvider =
    NotifierProvider<JourneyViewModel, JourneyState>(JourneyViewModel.new);
