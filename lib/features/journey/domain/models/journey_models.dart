import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/journey/domain/utils/journey_formatters.dart';

enum JourneyMilestoneStatus { reached, current, locked }

enum JourneyVisitTarget { detail, exploration }

class JourneyMilestone {
  final int km;
  final String reward;

  const JourneyMilestone({required this.km, required this.reward});
}

class JourneyComparison {
  final String route;
  final double km;

  const JourneyComparison({required this.route, required this.km});
}

class JourneyPlace {
  final String? catalogId;
  final double latitude;
  final double longitude;

  const JourneyPlace({
    required this.catalogId,
    required this.latitude,
    required this.longitude,
  });
}

class JourneyData {
  final List<double> lastSevenDaysKm;
  final double monthlyDistanceKm;
  final int recordedCheckIns;
  final int completedMissions;
  final List<JourneyMilestone> milestones;
  final List<JourneyComparison> comparisons;
  final double originLatitude;
  final double originLongitude;

  const JourneyData({
    required this.lastSevenDaysKm,
    required this.monthlyDistanceKm,
    required this.recordedCheckIns,
    required this.completedMissions,
    required this.milestones,
    required this.comparisons,
    required this.originLatitude,
    required this.originLongitude,
  });
}

class JourneyDayDistance {
  final DateTime date;
  final String label;
  final double km;
  final bool isToday;

  const JourneyDayDistance({
    required this.date,
    required this.label,
    required this.km,
    required this.isToday,
  });

  String get kmLabel => JourneyFormatters.decimal(km);
}

class JourneyVisit {
  final String key;
  final String name;
  final String location;
  final String dateLabel;
  final String category;
  final String imagePath;
  final String? destinationId;
  final double distanceFromUserKm;
  final JourneyVisitTarget target;

  const JourneyVisit({
    required this.key,
    required this.name,
    required this.location,
    required this.dateLabel,
    required this.category,
    required this.imagePath,
    required this.destinationId,
    required this.distanceFromUserKm,
    required this.target,
  });

  String get distanceLabel {
    final distance = distanceFromUserKm < 1
        ? AppNumberFormatter.formatDistanceKm(distanceFromUserKm)
        : '${JourneyFormatters.decimal(distanceFromUserKm)} km';
    return '$distance dari lokasimu';
  }
}
