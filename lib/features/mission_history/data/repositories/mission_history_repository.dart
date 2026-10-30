import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/destination_catalog.dart';
import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';
import 'package:viaja_app/core/config/sample_data.dart';

abstract class MissionHistoryRepository {
  List<CompletedMission> getCompletedMissions();
}

/// No sample history (release builds): only the server's missions show.
class EmptyMissionHistoryRepository implements MissionHistoryRepository {
  const EmptyMissionHistoryRepository();

  @override
  List<CompletedMission> getCompletedMissions() => const [];
}

class MockMissionHistoryRepository implements MissionHistoryRepository {
  const MockMissionHistoryRepository();

  static MissionHistoryCategory categoryOf(String catalogCategory) {
    switch (catalogCategory) {
      case DestinationCatalog.categoryAlam:
        return MissionHistoryCategory.alam;
      case DestinationCatalog.categoryBahari:
        return MissionHistoryCategory.bahari;
      default:
        return MissionHistoryCategory.budaya;
    }
  }

  static CompletedMission _fromCatalog({
    required CatalogDestination destination,
    required String missionId,
    required String title,
    required DateTime completedAt,
    required Duration duration,
    required double distanceKm,
    required int xpEarned,
    required List<(String, Duration)> waypoints,
  }) {
    final startedAt = completedAt.subtract(duration);
    return CompletedMission(
      id: '$missionId-${completedAt.millisecondsSinceEpoch}',
      missionId: missionId,
      title: title,
      destinationId: destination.id,
      destinationName: destination.name,
      regionLabel: destination.location,
      category: categoryOf(destination.category),
      imagePath: destination.imagePath,
      completedAt: completedAt,
      duration: duration,
      distanceKm: distanceKm,
      xpEarned: xpEarned,
      waypoints: [
        for (final (name, offset) in waypoints)
          CompletedWaypoint(name: name, reachedAt: startedAt.add(offset)),
      ],
      badge: MissionBadgeCatalog.forMission(
        missionId: missionId,
        title: title,
        xpReward: xpEarned,
      ),
    );
  }

  @override
  List<CompletedMission> getCompletedMissions() {
    return [
      _fromCatalog(
        destination: DestinationCatalog.kotaLamaSemarang,
        missionId: 'kota-lama-jejak',
        title: 'Jejak Kota Lama',
        completedAt: DateTime(2026, 9, 28, 10, 42),
        duration: const Duration(hours: 1, minutes: 25),
        distanceKm: 3.1,
        xpEarned: 400,
        waypoints: const [
          ('Gereja Blenduk', Duration(minutes: 1)),
          ('Taman Srigunting', Duration(minutes: 24)),
          ('Gedung Spiegel', Duration(minutes: 48)),
          ('Stasiun Tawang', Duration(hours: 1, minutes: 25)),
        ],
      ),
      _fromCatalog(
        destination: DestinationCatalog.lawangSewu,
        missionId: 'lawang-sewu-pintu-seribu',
        title: 'Misteri Pintu Seribu',
        completedAt: DateTime(2026, 9, 14, 15, 20),
        duration: const Duration(minutes: 58),
        distanceKm: 1.4,
        xpEarned: 180,
        waypoints: const [
          ('Lorong Pintu Seribu', Duration(minutes: 6)),
          ('Menara Air', Duration(minutes: 31)),
          ('Ruang Bawah Tanah', Duration(minutes: 58)),
        ],
      ),
      _fromCatalog(
        destination: DestinationCatalog.kawahIjen,
        missionId: 'ijen-blue-fire',
        title: 'Eksplorasi Api Biru Kawah Ijen',
        completedAt: DateTime(2026, 8, 30, 4, 55),
        duration: const Duration(hours: 3, minutes: 10),
        distanceKm: 6.8,
        xpEarned: 300,
        waypoints: const [
          ('Pos Paltuding', Duration(minutes: 2)),
          ('Pos Bunder', Duration(hours: 1, minutes: 5)),
          ('Bibir Kawah', Duration(hours: 2, minutes: 20)),
          ('Titik Api Biru', Duration(hours: 3, minutes: 10)),
        ],
      ),
      _fromCatalog(
        destination: DestinationCatalog.ranuKumbolo,
        missionId: 'ranu-kumbolo-sunrise',
        title: 'Matahari Terbit Tanjakan Cinta',
        completedAt: DateTime(2026, 8, 17, 6, 12),
        duration: const Duration(hours: 2, minutes: 5),
        distanceKm: 4.2,
        xpEarned: 250,
        waypoints: const [
          ('Tepi Danau Ranu Kumbolo', Duration(minutes: 3)),
          ('Puncak Tanjakan Cinta', Duration(hours: 1, minutes: 10)),
          ('Oro-Oro Ombo', Duration(hours: 2, minutes: 5)),
        ],
      ),
      _fromCatalog(
        destination: DestinationCatalog.candiGedongSongo,
        missionId: 'gedong-songo-kabut',
        title: 'Sembilan Candi Berkabut',
        completedAt: DateTime(2026, 7, 26, 9, 30),
        duration: const Duration(hours: 1, minutes: 40),
        distanceKm: 3.6,
        xpEarned: 220,
        waypoints: const [
          ('Candi Gedong I', Duration(minutes: 4)),
          ('Candi Gedong III', Duration(minutes: 35)),
          ('Sumber Air Panas', Duration(hours: 1, minutes: 5)),
          ('Candi Gedong V', Duration(hours: 1, minutes: 40)),
        ],
      ),
      _fromCatalog(
        destination: DestinationCatalog.curugLaweBenowo,
        missionId: 'curug-lawe-kembar',
        title: 'Jejak Air Terjun Kembar',
        completedAt: DateTime(2026, 7, 5, 11, 15),
        duration: const Duration(hours: 2, minutes: 20),
        distanceKm: 5.0,
        xpEarned: 160,
        waypoints: const [
          ('Gerbang Kalisidi', Duration(minutes: 2)),
          ('Curug Lawe', Duration(hours: 1, minutes: 15)),
          ('Curug Benowo', Duration(hours: 2, minutes: 20)),
        ],
      ),
    ];
  }
}

final missionHistoryRepositoryProvider = Provider<MissionHistoryRepository>((
  ref,
) {
  return SampleData.enabled
      ? const MockMissionHistoryRepository()
      : const EmptyMissionHistoryRepository();
});
