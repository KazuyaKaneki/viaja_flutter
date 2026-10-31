import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_location.dart';
import 'package:viaja_app/features/event/presentation/widgets/event_clue_sheet.dart';

class EventCarouselSection extends StatefulWidget {
  final List<EventLocation> locations;
  final int initialIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<EventLocation> onScan;
  final bool isEventCompleted;

  const EventCarouselSection({
    super.key,
    required this.locations,
    required this.initialIndex,
    required this.onPageChanged,
    required this.onScan,
    this.isEventCompleted = false,
  });

  @override
  State<EventCarouselSection> createState() => _EventCarouselSectionState();
}

class _EventCarouselSectionState extends State<EventCarouselSection> {
  late PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialIndex;
    _pageController = PageController(
      viewportFraction: 0.82,
      initialPage: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.locations.isEmpty) return const SizedBox.shrink();

    final activeLocation = widget.locations[_currentPage];
    final isClaimed = activeLocation.status == EventKeyStatus.claimed;
    final canScan = !isClaimed && !widget.isEventCompleted;

    String scanButtonText;
    if (isClaimed) {
      scanButtonText = 'KUNCI DIPEROLEH';
    } else if (widget.isEventCompleted) {
      scanButtonText = 'Event Berakhir';
    } else {
      scanButtonText = 'SCAN CODE';
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.locations.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                  widget.onPageChanged(index);
                },
                itemBuilder: (context, index) {
                  final loc = widget.locations[index];
                  final isFocused = index == _currentPage;

                  return AnimatedScale(
                    scale: isFocused ? 1.0 : 0.92,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    child: _CarouselCard(
                      location: loc,
                      onTapClue: () => EventClueSheet.show(context, loc),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(widget.locations.length, (index) {
                      final isSelected = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 6),
                        width: isSelected ? 22 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.infoCyan
                              : AppColors.cardWhite.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                  Text(
                    'GESER UNTUK JELAJAH',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateTextLight,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: canScan
                      ? () => widget.onScan(activeLocation)
                      : null,
                  icon: Icon(
                    Icons.filter_center_focus_rounded,
                    size: 18,
                    color: canScan
                        ? AppColors.cardWhite
                        : AppColors.slateTextLight,
                  ),
                  label: Text(
                    scanButtonText,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: canScan
                          ? AppColors.cardWhite
                          : AppColors.slateTextLight,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canScan
                        ? AppColors.cyanVibrant
                        : AppColors.eventSurfaceDark,
                    disabledBackgroundColor: AppColors.eventSurfaceDark,
                    elevation: 0,
                    side: canScan
                        ? BorderSide.none
                        : const BorderSide(color: AppColors.eventCardBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }
}

class _CarouselCard extends StatelessWidget {
  final EventLocation location;
  final VoidCallback onTapClue;

  const _CarouselCard({required this.location, required this.onTapClue});

  @override
  Widget build(BuildContext context) {
    final isClaimed = location.status == EventKeyStatus.claimed;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.eventCardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isClaimed
              ? AppColors.eventCardBorder
              : AppColors.eventBorderCyan,
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              location.photoAsset,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              errorBuilder: (context, error, stackTrace) => Container(
                color: AppColors.eventCardDark,
                child: const Icon(
                  Icons.landscape_rounded,
                  color: AppColors.infoCyan,
                  size: 48,
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.black.withValues(alpha: 0.35),
                    AppColors.transparent,
                    AppColors.eventBackgroundDark.withValues(alpha: 0.95),
                  ],
                  stops: const [0.0, 0.35, 0.85],
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.cardWhite.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 14,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.infoCyan,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '0${location.orderIndex} / 0${location.totalLocations}',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.cardWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Material(
                color: AppColors.eventSurfaceDark.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onTapClue,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.infoCyan.withValues(alpha: 0.5),
                      ),
                    ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        color: AppColors.infoCyan,
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${location.clues.length} Clue',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.infoCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
              ),
            Positioned(
              bottom: 18,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.infoCyan,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location.region,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.cardWhite.withValues(alpha: 0.85),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location.name,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.cardWhite,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    location.hint,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.slateTextLight,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isClaimed) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.slateBorder.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        'Kunci Diperoleh',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.rewardAmber,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
