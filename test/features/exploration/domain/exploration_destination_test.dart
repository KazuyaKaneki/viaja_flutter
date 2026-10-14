import 'package:flutter_test/flutter_test.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_category.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_geo_point.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';

void main() {
  group('ExplorationDestination Domain Tests', () {
    test('T01: ExplorationDestination equality and immutable fields test', () {
      const destination1 = ExplorationDestination(
        id: 'dest-1',
        name: 'Candi Borobudur',
        category: ExplorationCategory.wisataBudaya,
        latitude: -7.607874,
        longitude: 110.203751,
        rating: 4.9,
        reviewCount: 1200,
        xpReward: 350,
        isOpen: true,
        openingHours: '06:30–17:00',
        ticketPrice: 'Rp 50.000',
        distanceMeters: 353.39,
        address: 'Magelang, Jawa Tengah',
        description: 'Candi megah',
      );

      const destination2 = ExplorationDestination(
        id: 'dest-1',
        name: 'Candi Borobudur',
        category: ExplorationCategory.wisataBudaya,
        latitude: -7.607874,
        longitude: 110.203751,
        rating: 4.9,
        reviewCount: 1200,
        xpReward: 350,
        isOpen: true,
        openingHours: '06:30–17:00',
        ticketPrice: 'Rp 50.000',
        distanceMeters: 353.39,
        address: 'Magelang, Jawa Tengah',
        description: 'Candi megah',
      );

      expect(destination1, equals(destination2));
      expect(destination1.hashCode, equals(destination2.hashCode));
      expect(destination1.category, equals(ExplorationCategory.wisataBudaya));
      expect(destination1.category.label, equals('Wisata Budaya'));
      expect(destination1.walkingMinutes, equals(5));
    });

    test(
        'T02: ExplorationDestination copyWith creates updated instance with verified badge',
        () {
      const original = ExplorationDestination(
        id: 'dest-1',
        name: 'Candi Borobudur',
        category: ExplorationCategory.wisataBudaya,
        latitude: -7.607874,
        longitude: 110.203751,
        rating: 4.9,
        reviewCount: 1200,
        xpReward: 350,
        isOpen: true,
        openingHours: '06:30–17:00',
        ticketPrice: 'Rp 50.000',
        distanceMeters: 353.39,
        isVerified: false,
        address: 'Magelang',
        description: 'Candi',
      );

      final updated = original.copyWith(
        isVerified: true,
        trendingRank: 1,
        distanceMeters: 800.0,
      );

      expect(updated.isVerified, isTrue);
      expect(updated.trendingRank, equals(1));
      expect(updated.walkingMinutes, equals(10));
      expect(original.isVerified, isFalse);
      expect(original.trendingRank, isNull);
    });

    test('T03: ExplorationMission waypoints and immutability validation', () {
      const waypoint1 = ExplorationGeoPoint(
        latitude: -7.607874,
        longitude: 110.203751,
        label: 'Gerbang Utama',
      );
      const waypoint2 = ExplorationGeoPoint(
        latitude: -7.607500,
        longitude: 110.203500,
        label: 'Relief',
      );

      const mission = ExplorationMission(
        id: 'mgl-borobudur-challenge',
        title: 'Tantangan Borobudur',
        xpReward: 1200,
        waypointCount: 5,
        durationMinutes: 80,
        difficulty: 'Tingkat Sedang',
        unlockedOnlyAtLocation: true,
        waypoints: [waypoint1, waypoint2],
      );

      expect(mission.id, equals('mgl-borobudur-challenge'));
      expect(mission.xpReward, equals(1200));
      expect(mission.durationMinutes, equals(80));
      expect(mission.difficulty, equals('Tingkat Sedang'));
      expect(mission.waypoints.length, equals(2));
      expect(mission.waypoints.first.label, equals('Gerbang Utama'));
    });
  });
}
