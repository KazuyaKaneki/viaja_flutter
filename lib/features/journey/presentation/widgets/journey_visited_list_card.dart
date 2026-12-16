import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/theme/app_theme.dart';
import 'package:viaja_app/core/utils/app_number_formatter.dart';
import 'package:viaja_app/core/widgets/app_path_image.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
import 'package:viaja_app/features/journey/domain/utils/journey_formatters.dart';
import 'package:viaja_app/features/journey/presentation/widgets/journey_card.dart';

class JourneyVisitedListCard extends StatelessWidget {
  final JourneyState state;
  final ValueChanged<JourneyVisit> onVisitTap;

  const JourneyVisitedListCard({
    super.key,
    required this.state,
    required this.onVisitTap,
  });

  @override
  Widget build(BuildContext context) {
    return JourneyCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JourneyCardHeader(
            icon: Icons.photo_library_rounded,
            iconColor: AppColors.coastalCoral,
            title: 'Destinasi Dikunjungi',
            trailing: state.visitCountLabel,
          ),
          const SizedBox(height: 14),
          if (state.visits.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Belum ada destinasi dikunjungi.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: context.textMuted,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < state.visits.length; i++)
              _JourneyTimelineRow(
                visit: state.visits[i],
                isFirst: i == 0,
                isLast: i == state.visits.length - 1,
                onTap: () => onVisitTap(state.visits[i]),
              ),
        ],
      ),
    );
  }
}

class _JourneyTimelineRow extends StatelessWidget {
  final JourneyVisit visit;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  const _JourneyTimelineRow({
    required this.visit,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  String get _shortDistance {
    final km = visit.distanceFromUserKm;
    return km < 1
        ? AppNumberFormatter.formatDistanceKm(km)
        : '${JourneyFormatters.decimal(km)} km';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('journey-visit-${visit.key}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 16,
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: isFirst
                          ? AppColors.coastalCoral
                          : AppColors.streakPrimaryBlue,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.cardBg, width: 2),
                    ),
                  ),
                  if (!isLast) ...[
                    const SizedBox(height: 4),
                    Expanded(
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          color: context.isDarkMode
                              ? context.borderColor
                              : AppColors.coastalSkyBorder,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      visit.distanceFromUserKm > 0
                          ? '${visit.dateLabel} · $_shortDistance'
                          : visit.dateLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: context.brandColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      visit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      visit.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AppPathImage(
                  path: visit.imagePath,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  fallback: Container(
                    width: 56,
                    height: 56,
                    color: context.isDarkMode
                        ? context.subtleBg
                        : AppColors.coastalSkyLight,
                    child: Icon(
                      Icons.landscape_rounded,
                      color: context.brandColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
