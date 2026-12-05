import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_destination.dart';
import 'package:viaja_app/features/exploration/domain/models/exploration_mission.dart';
import 'package:viaja_app/features/feeds/domain/models/feed_models.dart';
import 'package:viaja_app/features/profile/domain/models/admin_curation_models.dart';

/// Arguments for the full-screen feed composer.
///
/// The composer has many optional seeds (destination, mission, badge, ...), so
/// they travel as one object through `GoRouter`'s `extra` channel instead of a
/// long query string.
class FeedCreatePostArgs {
  final String? initialDestinationName;
  final String? initialLocation;
  final String? initialSpot;
  final String? initialImagePath;
  final String? initialCaption;
  final String? initialMissionName;
  final int? initialXp;
  final FeedBadgeAttachment? initialBadge;
  final bool awardPostXp;
  final int? missionServerId;

  const FeedCreatePostArgs({
    this.initialDestinationName,
    this.initialLocation,
    this.initialSpot,
    this.initialImagePath,
    this.initialCaption,
    this.initialMissionName,
    this.initialXp,
    this.initialBadge,
    this.awardPostXp = true,
    this.missionServerId,
  });
}

/// Arguments for the story viewer. Stories are already loaded in the feeds
/// view model; passing the current list avoids a flash of stale data.
class FeedStoryArgs {
  final int initialIndex;
  final List<FeedStory>? stories;

  const FeedStoryArgs({this.initialIndex = 0, this.stories});
}

/// Arguments for the mission briefing page.
class ExplorationMissionBriefingArgs {
  final ExplorationDestination destination;
  final ExplorationMission? mission;

  const ExplorationMissionBriefingArgs({
    required this.destination,
    this.mission,
  });
}

/// Arguments for the admin event/mission contribution review page.
class AdminContributionReviewArgs {
  final AdminPendingEvent? event;
  final AdminPendingMission? mission;

  const AdminContributionReviewArgs({this.event, this.mission})
    : assert(event != null || mission != null);
}

/// Arguments for the full-screen contributor map picker.
class ContributorMapPickerArgs {
  final String title;
  final LatLng? selected;
  final LatLng startCenter;
  final List<LatLng> otherPoints;
  final int? radiusMeters;
  final Widget? searchBar;

  const ContributorMapPickerArgs({
    required this.title,
    required this.selected,
    required this.startCenter,
    this.otherPoints = const [],
    this.radiusMeters,
    this.searchBar,
  });
}
