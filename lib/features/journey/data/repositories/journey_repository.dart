import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/core/config/sample_data.dart';

abstract class JourneyRepository {
  JourneyData getJourney();

  JourneyPlace? placeFor(String destinationName);
}

class MockJourneyRepository implements JourneyRepository {
  static const List<double> _lastSevenDaysKm = [
    1.8,
    0,
    3.2,
    2.4,
    0.9,
    2.1,
    2.1,
  ];
  static const double _monthlyDistanceKm = 48.6;
  static const int _recordedCheckIns = 57;
  static const int _completedMissions = 24;

  static const List<JourneyMilestone> _milestones = [
    JourneyMilestone(km: 500, reward: 'Lencana Langkah Awal'),
    JourneyMilestone(km: 1000, reward: 'Lencana Jalur Panjang'),
    JourneyMilestone(km: 2000, reward: 'Lencana Lintas Pulau'),
    JourneyMilestone(km: 5000, reward: 'Lencana Nusantara'),
  ];

  static const List<JourneyComparison> _comparisons = [
    JourneyComparison(route: 'Jakarta–Bandung', km: 150),
    JourneyComparison(route: 'Jakarta–Surabaya', km: 780),
    JourneyComparison(route: 'Sabang–Merauke', km: 5245),
  ];

  static const Map<String, String> _catalogIdsByName = {
    'Candi Borobudur': DestinationCatalog.candiBorobudurId,
    'Kawah Ijen': DestinationCatalog.kawahIjenId,
    'Lawang Sewu': DestinationCatalog.lawangSewuId,
    'Pantai Pink': DestinationCatalog.pantaiPinkId,
    'Ranu Kumbolo': DestinationCatalog.ranuKumboloId,
    'Curug Lawe Benowo': DestinationCatalog.curugLaweBenowoId,
    'Candi Gedong Songo': DestinationCatalog.candiGedongSongoId,
  };

  static const Map<String, JourneyPlace> _uncataloguedPlaces = {
    'Gunung Bromo': JourneyPlace(
      catalogId: null,
      latitude: -7.942494,
      longitude: 112.953012,
    ),
  };

  @override
  JourneyData getJourney() {
    return const JourneyData(
      lastSevenDaysKm: _lastSevenDaysKm,
      monthlyDistanceKm: _monthlyDistanceKm,
      recordedCheckIns: _recordedCheckIns,
      completedMissions: _completedMissions,
      milestones: _milestones,
      comparisons: _comparisons,
      originLatitude: DestinationCatalog.simulatedUserLatitude,
      originLongitude: DestinationCatalog.simulatedUserLongitude,
    );
  }

  @override
  JourneyPlace? placeFor(String destinationName) {
    final catalogId = _catalogIdsByName[destinationName];
    if (catalogId != null) {
      final catalog = DestinationCatalog.byId(catalogId);
      if (catalog != null) {
        return JourneyPlace(
          catalogId: catalog.id,
          latitude: catalog.latitude,
          longitude: catalog.longitude,
        );
      }
    }
    return _uncataloguedPlaces[destinationName];
  }
}

/// Release builds: no sample distances or counts until the server's
/// journey arrives; milestones, comparisons and place lookup stay.
class EmptyJourneyRepository extends MockJourneyRepository {
  @override
  JourneyData getJourney() {
    return const JourneyData(
      lastSevenDaysKm: [0, 0, 0, 0, 0, 0, 0],
      monthlyDistanceKm: 0,
      recordedCheckIns: 0,
      completedMissions: 0,
      milestones: MockJourneyRepository._milestones,
      comparisons: MockJourneyRepository._comparisons,
      originLatitude: DestinationCatalog.simulatedUserLatitude,
      originLongitude: DestinationCatalog.simulatedUserLongitude,
    );
  }
}

final journeyRepositoryProvider = Provider<JourneyRepository>((ref) {
  return SampleData.enabled
      ? MockJourneyRepository()
      : EmptyJourneyRepository();
});
