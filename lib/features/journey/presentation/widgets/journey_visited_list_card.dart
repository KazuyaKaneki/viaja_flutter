import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/journey/domain/models/journey_models.dart';
import 'package:viaja_app/features/journey/domain/models/journey_state.dart';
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JourneyCardHeader(
            icon: Icons.photo_library_rounded,
            title: 'Destinasi yang Dikunjungi',
            trailing: state.visitCountLabel,
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < state.visits.length; i++) ...[
            if (i > 0) Container(height: 1, color: AppColors.slateDivider),
            _JourneyVisitTile(
              visit: state.visits[i],
              onTap: () => onVisitTap(state.visits[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _JourneyVisitTile extends StatelessWidget {
  final JourneyVisit visit;
  final VoidCallback onTap;

  const _JourneyVisitTile({required this.visit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('journey-visit-${visit.key}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                visit.imagePath,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 60,
                  height: 60,
                  color: AppColors.statMintPastel,
                  child: const Icon(
                    Icons.landscape_rounded,
                    color: AppColors.statMintIcon,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slateTextDark,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 13,
                        color: AppColors.slateTextLight,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          visit.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.slateTextMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _JourneyChip(
                        icon: Icons.event_rounded,
                        label: visit.dateLabel,
                        background: AppColors.slateDivider,
                        foreground: AppColors.slateTextMedium,
                      ),
                      _JourneyChip(
                        icon: Icons.near_me_rounded,
                        label: visit.distanceLabel,
                        background: AppColors.statMintPastel,
                        foreground: AppColors.statMintText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.slateTextLight,
            ),
          ],
        ),
      ),
    );
  }
}

class _JourneyChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _JourneyChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
