import 'package:flutter/material.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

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
