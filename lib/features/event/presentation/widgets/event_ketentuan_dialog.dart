import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/routing/app_nav.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/features/event/domain/models/event_info.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class EventKetentuanDialog extends StatelessWidget {
  final List<EventKetentuanItem> terms;

  /// Name of the event the terms belong to, shown under the title.
  final String eventTitle;

  const EventKetentuanDialog({
    super.key,
    required this.terms,
    this.eventTitle = '',
  });

  static Future<void> show(
    BuildContext context, {
    required List<EventKetentuanItem> terms,
    String eventTitle = '',
  }) {
    return showViajaDialog<void>(
      context: context,
      barrierColor: AppColors.eventModalOverlay,
      builder: (ctx) =>
          EventKetentuanDialog(terms: terms, eventTitle: eventTitle),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.eventSurfaceDark,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.eventCardBorder, width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowMedium,
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (terms.isEmpty)
                        _buildTermCard(
                          const EventKetentuanItem(
                            number: 1,
                            title: 'Penentuan Pemenang',
                            description:
                                'Urutan pemenang berdasarkan poin terbanyak, lalu jumlah kode terbanyak, lalu waktu tercepat menebus kode terakhir. Banyak peserta bisa mengklaim pos yang sama.',
                          ),
                          0,
                        )
                      else
                        for (var i = 0; i < terms.length; i++) ...[
                          _buildTermCard(terms[i], i),
                          if (i < terms.length - 1) const SizedBox(height: 12),
                        ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.infoCyanDark.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.infoCyan.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.article_outlined,
                        size: 13,
                        color: AppColors.infoCyan,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'INFO RESMI EVENT',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: AppColors.infoCyan,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ketentuan & Mekanisme Event',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                    height: 1.25,
                  ),
                ),
                if (eventTitle.isNotEmpty) const SizedBox(height: 4),
                if (eventTitle.isNotEmpty)
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.infoCyan,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          eventTitle,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.slateTextLight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => AppNav.pop(context),
            icon: const Icon(
              Icons.close_rounded,
              color: AppColors.cardWhite,
              size: 18,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.cardWhite.withValues(alpha: 0.1),
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermCard(EventKetentuanItem term, int index) {
    final isAmber = index % 2 == 0;
    final accentColor = isAmber ? AppColors.rewardAmber : AppColors.infoCyan;
    final iconData = _getIconForIndex(index);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.eventCardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.eventCardBorder, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: accentColor.withValues(alpha: 0.4)),
            ),
            child: Icon(iconData, color: accentColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        term.number.toString().padLeft(2, '0'),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        term.title,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.cardWhite,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  term.description,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.slateTextLight,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.vpn_key_rounded;
      case 1:
        return Icons.access_time_filled_rounded;
      case 2:
        return Icons.stars_rounded;
      case 3:
      default:
        return Icons.card_giftcard_rounded;
    }
  }
}
