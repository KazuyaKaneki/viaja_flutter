import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/exploration/presentation/providers/exploration_map_providers.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class ExplorationMapStyleSheet extends ConsumerWidget {
  const ExplorationMapStyleSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showViajaBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardWhite,
      constraints: ResponsiveLayout.sheetConstraints(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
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
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slateBorderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Lapisan Peta',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.slateTextDark,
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
              ? AppColors.brandBluePastel.withValues(alpha: 0.5)
              : AppColors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.brandBlue : AppColors.slateBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.brandBluePastel
                    : AppColors.slateDivider,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _iconFor(style),
                size: 20,
                color: isSelected
                    ? AppColors.brandBlue
                    : AppColors.slateTextMuted,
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
                          ? AppColors.brandBlue
                          : AppColors.slateTextDark,
                    ),
                  ),
                  Text(
                    style.description,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.slateTextMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_rounded,
                size: 18,
                color: AppColors.brandBlue,
              ),
          ],
        ),
      ),
    );
  }
}
