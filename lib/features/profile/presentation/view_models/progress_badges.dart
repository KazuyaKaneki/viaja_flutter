import 'package:viaja_app/core/data/mission_badge_catalog.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/features/mission_history/domain/models/completed_mission.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';
import 'package:viaja_app/features/streak/domain/models/streak_models.dart';

class ProgressBadges {
  const ProgressBadges._();

  static const String streakIdPrefix = 'streak-';
  static const String distanceIdPrefix = 'jarak-';

  static String _rewardName(String reward) =>
      reward.replaceFirst(RegExp(r'^Lencana\s+'), '');

  static List<ProfileBadge> streak(StreakData data) {
    final best = data.currentStreak > data.recordStreak
        ? data.currentStreak
        : data.recordStreak;
    return [
      for (final milestone in data.milestones)
        if (milestone.rewardType == StreakMilestoneRewardType.badge)
          ProfileBadge(
            id: '$streakIdPrefix${milestone.day}',
            name: _rewardName(milestone.reward),
            subtitle: '${milestone.day} Hari Streak',
            location: 'Streak harian Viaja',
            description:
                'Diberikan kepada penjelajah yang menjaga api streak menyala selama ${milestone.day} hari berturut-turut.',
            category: BadgeCategory.streak,
            xpReward: milestone.day * 10,
            isUnlocked: best >= milestone.day,
            difficulty: milestone.day >= 30
                ? BadgeDifficulty.hard
                : BadgeDifficulty.medium,
            verificationMethod: 'Aktivitas harian tercatat',
            requirements: [
              BadgeRequirementItem(
                title:
                    'Selesaikan misi harian atau check-in ${milestone.day} hari berturut-turut',
                isCompleted: best >= milestone.day,
              ),
            ],
            iconKey: 'flame',
            progressCurrent: data.currentStreak,
            progressTarget: milestone.day,
            progressUnit: 'hari',
          ),
    ];
  }

  static List<ProfileBadge> distance({
    required List<JourneyMilestone> milestones,
    required double totalKm,
  }) {
    return [
      for (final milestone in milestones)
        ProfileBadge(
          id: '$distanceIdPrefix${milestone.km}',
          name: _rewardName(milestone.reward),
          subtitle:
              '${AppNumberFormatter.formatThousands(milestone.km)} km Ditempuh',
          location: 'Jarak tempuh Viaja',
          description:
              'Diberikan kepada penjelajah yang telah menempuh ${AppNumberFormatter.formatThousands(milestone.km)} km perjalanan tercatat bersama Viaja.',
          category: BadgeCategory.distance,
          xpReward: milestone.km ~/ 5,
          isUnlocked: totalKm >= milestone.km,
          difficulty: milestone.km >= 2000
              ? BadgeDifficulty.hard
              : milestone.km >= 1000
              ? BadgeDifficulty.medium
              : BadgeDifficulty.easy,
          verificationMethod: 'GPS perjalanan tercatat',
          requirements: [
            BadgeRequirementItem(
              title:
                  'Tempuh total ${AppNumberFormatter.formatThousands(milestone.km)} km perjalanan',
              isCompleted: totalKm >= milestone.km,
            ),
          ],
          iconKey: 'route',
          progressCurrent: totalKm.floor(),
          progressTarget: milestone.km,
          progressUnit: 'km',
        ),
    ];
  }

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static BadgeDifficulty _difficultyOf(MissionBadgeRarity rarity) {
    switch (rarity) {
      case MissionBadgeRarity.common:
        return BadgeDifficulty.easy;
      case MissionBadgeRarity.rare:
        return BadgeDifficulty.medium;
      case MissionBadgeRarity.epic:
      case MissionBadgeRarity.legendary:
        return BadgeDifficulty.hard;
    }
  }

  static List<ProfileBadge> mission(List<CompletedMission> missions) {
    final seen = <String>{};
    return [
      for (final mission in missions)
        if (seen.add(mission.badge.id))
          ProfileBadge(
            id: mission.badge.id,
            name: mission.badge.name,
            subtitle: mission.badge.subtitle,
            location: '${mission.destinationName} • ${mission.regionLabel}',
            description:
                'Diraih setelah menuntaskan misi "${mission.title}" di ${mission.destinationName}.',
            category: BadgeCategory.mission,
            xpReward: mission.xpEarned,
            isUnlocked: true,
            difficulty: _difficultyOf(mission.badge.rarity),
            completionDate:
                '${mission.completedAt.day} ${_months[mission.completedAt.month - 1]} ${mission.completedAt.year}',
            verificationMethod: 'Waypoint misi terverifikasi',
            requirements: [
              for (final waypoint in mission.waypoints)
                BadgeRequirementItem(title: 'Capai ${waypoint.name}'),
            ],
            iconKey: mission.badge.iconKey,
          ),
    ];
  }
}
