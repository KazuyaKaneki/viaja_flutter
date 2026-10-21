import 'package:flutter/widgets.dart';

class DestinationFacilityItem {
  final String name;
  final IconData icon;

  const DestinationFacilityItem({
    required this.name,
    required this.icon,
  });
}

class Destination {
  final String id;
  final String name;
  final String location;
  final String description;
  final String about;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final String imagePath;
  final String category;
  final List<String> tags;
  final int xpReward;
  final String coordinates;
  final String trekDuration;
  final String adventureCategory;
  final String difficulty;
  final int ticketPriceValue;
  final String openingHours;
  final String ticketPrice;
  final List<String> facilities;
  final String tagline;
  final String fullAddress;
  final String? missionTitle;
  final String? missionDescription;
  final int? missionXp;
  final int? missionWaypointCount;
  final int weatherTemperature;
  final String weatherCondition;
  final String bestVisitTime;
  final String uvIndex;
  final String facilityStatus;
  final List<DestinationFacilityItem> facilityItems;

  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.about,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.imagePath,
    required this.category,
    required this.tags,
    required this.xpReward,
    this.coordinates = '',
    this.trekDuration = '',
    this.adventureCategory = 'Gunung & Alam',
    this.difficulty = 'Sedang',
    this.ticketPriceValue = 0,
    required this.openingHours,
    required this.ticketPrice,
    required this.facilities,
    this.tagline = '',
    this.fullAddress = '',
    this.missionTitle,
    this.missionDescription,
    this.missionXp,
    this.missionWaypointCount,
    this.weatherTemperature = 26,
    this.weatherCondition = 'Cerah Berawan',
    this.bestVisitTime = '06:30 - 09:00 WIB',
    this.uvIndex = 'Rendah (2)',
    this.facilityStatus = 'Lengkap & Terawat',
    this.facilityItems = const [],
  });

  int get trendingScore => (reviewCount * rating).round();
}
