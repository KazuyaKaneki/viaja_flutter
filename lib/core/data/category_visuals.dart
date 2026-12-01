import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

/// Shared visual identity (color + icon) for destination and gallery
/// categories, used consistently across map pins and category pickers.
class CategoryVisual {
  final Color color;
  final IconData icon;

  const CategoryVisual({required this.color, required this.icon});
}

/// Resolves the icon and accent color for any canonical destination category
/// label (or "Semua" reset option).
CategoryVisual resolveCategoryVisual(
  String? categoryLabel, {
  CategoryVisual? fallback,
}) {
  final name = categoryLabel?.trim().toLowerCase() ?? '';
  if (name.startsWith('semua')) {
    return const CategoryVisual(
      color: AppColors.brandBlue,
      icon: Icons.apps_rounded,
    );
  }
  if (name.contains('gunung') || name.contains('pendakian')) {
    return const CategoryVisual(
      color: AppColors.successGreen,
      icon: Icons.terrain_rounded,
    );
  }
  if (name.contains('bahari') ||
      name.contains('kepulauan') ||
      name.contains('pantai')) {
    return const CategoryVisual(
      color: AppColors.infoCyanDark,
      icon: Icons.waves_rounded,
    );
  }
  if (name.contains('budaya') ||
      name.contains('candi') ||
      name.contains('museum')) {
    return const CategoryVisual(
      color: AppColors.rewardAmber,
      icon: Icons.account_balance_rounded,
    );
  }
  if (name.contains('kuliner')) {
    return const CategoryVisual(
      color: AppColors.streakOrange,
      icon: Icons.restaurant_rounded,
    );
  }
  if (name.contains('hutan') || name.contains('rimba')) {
    return const CategoryVisual(
      color: Color(0xFF15803D),
      icon: Icons.forest_rounded,
    );
  }
  if (name.contains('danau') ||
      name.contains('air terjun') ||
      name.contains('curug') ||
      name.contains('waduk')) {
    return const CategoryVisual(
      color: Color(0xFF0284C7),
      icon: Icons.water_drop_rounded,
    );
  }
  if (name.contains('desa') || name.contains('adat')) {
    return const CategoryVisual(
      color: Color(0xFFB45309),
      icon: Icons.holiday_village_rounded,
    );
  }
  if (name.contains('gua') || name.contains('karst')) {
    return const CategoryVisual(
      color: Color(0xFF475569),
      icon: Icons.landscape_rounded,
    );
  }
  if (name.contains('satwa') ||
      name.contains('taman nasional') ||
      name.contains('fauna')) {
    return const CategoryVisual(
      color: Color(0xFF65A30D),
      icon: Icons.pets_rounded,
    );
  }
  if (name.contains('sejarah') ||
      name.contains('benteng') ||
      name.contains('monumen')) {
    return const CategoryVisual(
      color: AppColors.missionPurpleDark,
      icon: Icons.fort_rounded,
    );
  }
  if (name.contains('air panas') || name.contains('pemandian')) {
    return const CategoryVisual(
      color: Color(0xFFE11D48),
      icon: Icons.hot_tub_rounded,
    );
  }
  if (name.contains('pulau')) {
    return const CategoryVisual(
      color: Color(0xFF0EA5E9),
      icon: Icons.beach_access_rounded,
    );
  }
  if (name.contains('savana') ||
      name.contains('stepa') ||
      name.contains('padang')) {
    return const CategoryVisual(
      color: Color(0xFFCA8A04),
      icon: Icons.grass_rounded,
    );
  }
  if (name.contains('mangrove') || name.contains('ekowisata')) {
    return const CategoryVisual(
      color: Color(0xFF0D9488),
      icon: Icons.park_rounded,
    );
  }
  if (name.contains('agro') ||
      name.contains('perkebunan') ||
      name.contains('kebun')) {
    return const CategoryVisual(
      color: Color(0xFF4D7C0F),
      icon: Icons.agriculture_rounded,
    );
  }

  return fallback ??
      const CategoryVisual(
        color: AppColors.brandBlue,
        icon: Icons.category_rounded,
      );
}

/// Maps Laravel `Category` (`icon` and `hex_color`) values to Flutter visuals.
class CategoryVisuals {
  const CategoryVisuals._();

  static const Map<String, IconData> _iconMap = {
    'lucide:mountain': Icons.terrain_rounded,
    'lucide:mountain-snow': Icons.landscape_rounded,
    'lucide:waves': Icons.waves_rounded,
    'lucide:landmark': Icons.account_balance_rounded,
    'lucide:utensils': Icons.restaurant_rounded,
    'lucide:trees': Icons.park_rounded,
    'lucide:droplets': Icons.water_drop_rounded,
    'lucide:house': Icons.home_rounded,
    'lucide:paw-print': Icons.pets_rounded,
    'lucide:castle': Icons.castle_rounded,
    'lucide:thermometer': Icons.thermostat_rounded,
    'lucide:anchor': Icons.anchor_rounded,
    'lucide:sun': Icons.wb_sunny_rounded,
    'lucide:leaf': Icons.eco_rounded,
    'lucide:coffee': Icons.local_cafe_rounded,
    'solar:mountains-bold': Icons.terrain_rounded,
    'solar:buildings-2-bold': Icons.account_balance_rounded,
    'solar:waterdrops-bold': Icons.water_drop_rounded,
    'solar:trees-bold': Icons.park_rounded,
    'solar:folder-bold': Icons.place_rounded,
  };

  /// Parses `#RRGGBB` or `#AARRGGBB` from `Category.hex_color`.
  static Color colorFromHex(
    String? hex, {
    Color fallback = AppColors.brandBlue,
  }) {
    final raw = hex?.trim();
    if (raw == null || raw.isEmpty) return fallback;
    final clean = raw.startsWith('#') ? raw.substring(1) : raw;
    if (clean.length == 6) {
      final parsed = int.tryParse('FF$clean', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (clean.length == 8) {
      final parsed = int.tryParse(clean, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }

  /// Resolves `Category.icon` (e.g. `lucide:mountain`, `solar:mountains-bold`)
  /// into a Material [IconData], returning [fallback] when unset or unknown.
  static IconData iconFor(
    String? iconName, {
    IconData fallback = Icons.place_rounded,
  }) {
    final key = iconName?.trim().toLowerCase();
    if (key == null || key.isEmpty) return fallback;
    return _iconMap[key] ?? fallback;
  }
}
