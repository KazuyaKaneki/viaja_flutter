import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';

abstract class JourneyRepository {
  JourneyData getJourney();

  JourneyPlace? placeFor(String destinationName);
}

/// Empty until the signed-in user's journey is loaded from the server.
class EmptyJourneyRepository implements JourneyRepository {
  const EmptyJourneyRepository();

  @override
  JourneyData getJourney() => const JourneyData(
    lastSevenDaysKm: [0, 0, 0, 0, 0, 0, 0],
    monthlyDistanceKm: 0,
    recordedCheckIns: 0,
    completedMissions: 0,
    milestones: [],
    comparisons: [],
    originLatitude: 0,
    originLongitude: 0,
  );

  @override
  JourneyPlace? placeFor(String destinationName) => null;
}

final journeyRepositoryProvider = Provider<JourneyRepository>(
  (ref) => const EmptyJourneyRepository(),
);
