import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ExplorationMapStyleSheet extends ConsumerWidget {
  const ExplorationMapStyleSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showViajaAdaptivePicker<void>(
      context: context,
      maxDialogWidth: 420,
      backgroundColor: context.cardBg,
      builder: (_) => const ExplorationMapStyleSheet(),
    );
  }

  IconData _iconFor(ExplorationMapStyle style) {
    return switch (style) {
      ExplorationMapStyle.standard => Icons.map_outlined,
      ExplorationMapStyle.satellite => Icons.satellite_alt_outlined,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(explorationMapStyleProvider);

    return SafeArea(
      top: false,
      key: const ValueKey('exploration-map-style-sheet'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!ResponsiveLayout.isTabletOrDesktop(context)) ...[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              'Lapisan Peta',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            for (final style in ExplorationMapStyle.values)
              _buildOption(context, ref, style, style == selected),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    WidgetRef ref,
    ExplorationMapStyle style,
    bool isSelected,
  ) {
    return InkWell(
      key: ValueKey('map-style-option-${style.name}'),
      onTap: () {
        ref.read(explorationMapStyleProvider.notifier).select(style);
        AppNav.pop(context);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? (context.isDarkMode
                  ? context.brandColor.withValues(alpha: 0.14)
                  : AppColors.brandBluePastel.withValues(alpha: 0.5))
              : AppColors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? context.brandColor : context.borderColor,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected
                    ? (context.isDarkMode
                        ? context.brandColor.withValues(alpha: 0.18)
                        : AppColors.brandBluePastel)
                    : context.subtleBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _iconFor(style),
                size: 20,
                color: isSelected ? context.brandColor : context.textMuted,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    style.label,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: isSelected
                          ? context.brandColor
                          : context.textPrimary,
                    ),
                  ),
                  Text(
                    style.description,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_rounded,
                size: 18,
                color: context.brandColor,
              ),
          ],
        ),
      ),
    );
  }
}
