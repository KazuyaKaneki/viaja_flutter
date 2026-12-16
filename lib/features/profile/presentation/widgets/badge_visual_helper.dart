import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/profile_models.dart';

class BadgeVisualHelper {
  static IconData getBadgeIcon(String key) {
    switch (key) {
      case 'star':
        return Icons.star_rounded;
      case 'ice':
        return Icons.ac_unit_rounded;
      case 'pin':
        return Icons.location_on_rounded;
      case 'leaf':
        return Icons.eco_rounded;
      case 'museum':
        return Icons.account_balance_rounded;
      case 'forest':
        return Icons.forest_rounded;
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'mountain':
        return Icons.terrain_rounded;
      case 'mountain_lake':
        return Icons.landscape_rounded;
      case 'water':
        return Icons.waves_rounded;
      case 'island':
        return Icons.travel_explore_rounded;
      case 'sailboat':
        return Icons.sailing_rounded;
      case 'map':
        return Icons.map_rounded;
      case 'flame':
        return Icons.local_fire_department_rounded;
      case 'route':
        return Icons.hiking_rounded;
      case 'flag':
        return Icons.flag_rounded;
      default:
        return Icons.military_tech_rounded;
    }
  }

  static LinearGradient getBadgeGradient(
    String key, {
    BadgeCategory? category,
    bool isUnlocked = true,
  }) {
    if (!isUnlocked) {
      return const LinearGradient(
        colors: [AppColors.slateBorder, AppColors.slateTextLight],
      );
    }
    switch (key) {
      case 'ice':
        return const LinearGradient(
          colors: [AppColors.infoCyan, AppColors.brandBlue],
        );
      case 'pin':
        return const LinearGradient(
          colors: [AppColors.missionPurple, AppColors.brandBlue],
        );
      case 'leaf':
        return const LinearGradient(
          colors: [AppColors.successGreen, AppColors.successGreenDark],
        );
      case 'museum':
        return const LinearGradient(
          colors: [AppColors.tierBronzeStart, AppColors.tierBronzeEnd],
        );
      case 'forest':
        return const LinearGradient(
          colors: [AppColors.successGreenDark, AppColors.infoCyanDark],
        );
      case 'fire':
        return const LinearGradient(
          colors: [AppColors.streakOrange, AppColors.badgeRed],
        );
      case 'mountain':
        return const LinearGradient(
          colors: [AppColors.streakOrange, AppColors.rewardAmberDark],
        );
      case 'mountain_lake':
        return const LinearGradient(
          colors: [AppColors.infoCyanDark, AppColors.brandBlue],
        );
      case 'water':
        return const LinearGradient(
          colors: [AppColors.infoCyan, AppColors.brandBlueLight],
        );
      case 'island':
        return const LinearGradient(
          colors: [AppColors.infoCyan, AppColors.successGreen],
        );
      case 'sailboat':
        return const LinearGradient(
          colors: [AppColors.brandBlueLight, AppColors.brandBlueDark],
        );
      case 'map':
        return const LinearGradient(
          colors: [AppColors.missionPurple, AppColors.infoCyanDark],
        );
      case 'flame':
        return AppColors.streakProgressGradient;
      case 'route':
        return const LinearGradient(
          colors: [AppColors.successGreen, AppColors.infoCyanDark],
        );
      case 'star':
      default:
        if (category == BadgeCategory.unesco) {
          return const LinearGradient(
            colors: [AppColors.successGreen, AppColors.successGreenDark],
          );
        }
        if (category == BadgeCategory.volcanic) {
          return const LinearGradient(
            colors: [AppColors.streakOrange, AppColors.badgeRed],
          );
        }
        if (category == BadgeCategory.marine) {
          return const LinearGradient(
            colors: [AppColors.infoCyan, AppColors.brandBlue],
          );
        }
        return const LinearGradient(
          colors: [AppColors.tierGoldStart, AppColors.rewardAmber],
        );
    }
  }

  static Color getBadgeBg(
    String key, {
    BadgeCategory? category,
    bool isDarkMode = false,
  }) {
    if (isDarkMode) {
      switch (key) {
        case 'ice':
        case 'water':
        case 'mountain_lake':
        case 'island':
          return AppColors.infoCyan.withValues(alpha: 0.16);
        case 'pin':
        case 'map':
          return AppColors.missionPurple.withValues(alpha: 0.16);
        case 'leaf':
        case 'forest':
        case 'route':
          return AppColors.successGreen.withValues(alpha: 0.16);
        case 'museum':
        case 'fire':
        case 'mountain':
        case 'flame':
          return AppColors.streakOrange.withValues(alpha: 0.16);
        case 'sailboat':
          return AppColors.brandBlueLight.withValues(alpha: 0.16);
        case 'star':
        default:
          return AppColors.rewardAmber.withValues(alpha: 0.16);
      }
    }
    switch (key) {
      case 'ice':
        return AppColors.infoCyanPastel.withValues(alpha: 0.45);
      case 'pin':
        return AppColors.missionPurplePastel.withValues(alpha: 0.45);
      case 'leaf':
        return AppColors.successGreenPastel.withValues(alpha: 0.4);
      case 'museum':
        return AppColors.tierBronzePastel.withValues(alpha: 0.4);
      case 'forest':
        return AppColors.successGreenPastel.withValues(alpha: 0.4);
      case 'fire':
        return AppColors.streakOrangePastel.withValues(alpha: 0.45);
      case 'mountain':
        return AppColors.streakOrangePastel.withValues(alpha: 0.4);
      case 'mountain_lake':
        return AppColors.infoCyanPastel.withValues(alpha: 0.4);
      case 'water':
        return AppColors.infoCyanPastel.withValues(alpha: 0.45);
      case 'island':
        return AppColors.infoCyanPastel.withValues(alpha: 0.4);
      case 'sailboat':
        return AppColors.brandBluePastel.withValues(alpha: 0.4);
      case 'map':
        return AppColors.missionPurplePastel.withValues(alpha: 0.45);
      case 'flame':
        return AppColors.streakPeach.withValues(alpha: 0.6);
      case 'route':
        return AppColors.successGreenPastel.withValues(alpha: 0.45);
      case 'star':
      default:
        return AppColors.rewardAmberPastel.withValues(alpha: 0.35);
    }
  }

  static Color getBadgeBorder(String key, {BadgeCategory? category}) {
    switch (key) {
      case 'ice':
        return AppColors.infoCyan.withValues(alpha: 0.45);
      case 'pin':
        return AppColors.missionPurple.withValues(alpha: 0.4);
      case 'leaf':
        return AppColors.successGreen.withValues(alpha: 0.4);
      case 'museum':
        return AppColors.tierBronzeBorder.withValues(alpha: 0.45);
      case 'forest':
        return AppColors.successGreenDark.withValues(alpha: 0.4);
      case 'fire':
        return AppColors.badgeRed.withValues(alpha: 0.4);
      case 'mountain':
        return AppColors.streakOrange.withValues(alpha: 0.4);
      case 'mountain_lake':
        return AppColors.infoCyanDark.withValues(alpha: 0.4);
      case 'water':
        return AppColors.infoCyan.withValues(alpha: 0.45);
      case 'island':
        return AppColors.successGreen.withValues(alpha: 0.4);
      case 'sailboat':
        return AppColors.brandBlue.withValues(alpha: 0.4);
      case 'map':
        return AppColors.missionPurple.withValues(alpha: 0.4);
      case 'flame':
        return AppColors.streakOrange.withValues(alpha: 0.4);
      case 'route':
        return AppColors.successGreen.withValues(alpha: 0.4);
      case 'star':
      default:
        return AppColors.rewardAmberBorder.withValues(alpha: 0.5);
    }
  }

  static Color getBadgeShadowColor(
    String key, {
    BadgeCategory? category,
    bool isUnlocked = true,
  }) {
    if (!isUnlocked) return AppColors.shadowLight;
    switch (key) {
      case 'ice':
      case 'water':
      case 'mountain_lake':
        return AppColors.brandBlue.withValues(alpha: 0.35);
      case 'pin':
      case 'map':
        return AppColors.missionPurple.withValues(alpha: 0.35);
      case 'leaf':
      case 'forest':
      case 'island':
        return AppColors.successGreen.withValues(alpha: 0.35);
      case 'museum':
        return AppColors.tierBronzeBorder.withValues(alpha: 0.35);
      case 'fire':
        return AppColors.badgeRed.withValues(alpha: 0.35);
      case 'flame':
        return AppColors.streakOrange.withValues(alpha: 0.35);
      case 'route':
        return AppColors.successGreen.withValues(alpha: 0.35);
      case 'mountain':
        return AppColors.streakOrange.withValues(alpha: 0.35);
      case 'sailboat':
        return AppColors.brandBlueDark.withValues(alpha: 0.35);
      case 'star':
      default:
        return AppColors.rewardAmber.withValues(alpha: 0.35);
    }
  }
}
