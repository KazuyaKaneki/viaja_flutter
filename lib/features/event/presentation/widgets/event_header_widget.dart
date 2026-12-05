import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';

class EventHeaderWidget extends StatelessWidget {
  final String roundTitle;
  final String title;
  final String subtitle;
  final bool isListView;
  final VoidCallback onToggleView;
  final VoidCallback onOpenPrize;

  const EventHeaderWidget({
    super.key,
    required this.roundTitle,
    required this.title,
    required this.subtitle,
    required this.isListView,
    required this.onToggleView,
    required this.onOpenPrize,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveCenter(
      maxWidth: 1080,
      padding: EdgeInsets.fromLTRB(
        ResponsiveLayout.horizontalPadding(context),
        8,
        ResponsiveLayout.horizontalPadding(context),
        12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.cardWhite,
                size: 20,
              ),
              onPressed: () => AppNav.maybePop(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  roundTitle,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.infoCyan,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.slateTextMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                isListView
                    ? Icons.view_carousel_rounded
                    : Icons.format_list_bulleted_rounded,
                color: AppColors.infoCyan,
                size: 18,
              ),
              onPressed: onToggleView,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.cardWhite.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.emoji_events_outlined,
                color: AppColors.rewardAmber,
                size: 18,
              ),
              onPressed: onOpenPrize,
            ),
          ),
        ],
      ),
    );
  }
}
