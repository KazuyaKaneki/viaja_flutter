import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:viaja_app/core/data/category_names_provider.dart';
import 'package:viaja_app/core/data/category_visuals.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/profile/domain/models/contributor_models.dart';

/// Shared category chip used across all category displays and form/filter fields.
///
/// The remove (`✕`) button is rendered **only** when [onRemove] is provided
/// (for form/filter fields). Read-only displays omit [onRemove].
class CategoryChip extends StatelessWidget {
  final String label;
  final String? icon;
  final String? hexColor;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final bool compact;

  const CategoryChip({
    super.key,
    required this.label,
    this.icon,
    this.hexColor,
    this.onTap,
    this.onRemove,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return const SizedBox.shrink();

    var resolvedIcon = icon;
    var resolvedHex = hexColor;
    if ((resolvedIcon == null || resolvedIcon.isEmpty) ||
        (resolvedHex == null || resolvedHex.isEmpty)) {
      try {
        final categories =
            ProviderScope.containerOf(
              context,
              listen: false,
            ).read(publicCategoriesProvider).asData?.value ??
            const <DestinationCategory>[];
        final target = trimmed.toLowerCase();
        for (final cat in categories) {
          if (cat.name.trim().toLowerCase() == target) {
            resolvedIcon ??= cat.icon;
            resolvedHex ??= cat.hexColor;
            break;
          }
        }
      } catch (_) {
        // Allow rendering in standalone widget trees without ProviderScope.
      }
    }

    final fallbackVisual = resolveCategoryVisual(trimmed);
    final color = CategoryVisuals.colorFromHex(
      resolvedHex,
      fallback: fallbackVisual.color,
    );
    final iconData = CategoryVisuals.iconFor(
      resolvedIcon,
      fallback: fallbackVisual.icon,
    );

    final horizontalPad = compact ? 8.0 : 10.0;
    final verticalPad = compact ? 3.5 : 5.0;
    final iconSize = compact ? 12.0 : 14.0;
    final fontSize = compact ? 10.5 : 12.0;

    final chip = Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPad,
        vertical: verticalPad,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardWhite.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, size: iconSize, color: color),
          SizedBox(width: compact ? 4 : 5),
          Flexible(
            child: Text(
              trimmed,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onRemove,
              child: Icon(Icons.close_rounded, size: iconSize, color: color),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return chip;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: chip,
      ),
    );
  }
}
