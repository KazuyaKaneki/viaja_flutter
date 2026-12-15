import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:viaja_app/core/responsive/responsive_layout.dart';
import 'package:viaja_app/core/theme/app_colors.dart';
import 'package:viaja_app/core/widgets/clipped_sheet_surface.dart';
import 'package:viaja_app/core/widgets/viaja_overlays.dart';

class EventKeyFoundSheet extends StatelessWidget {
  final String locationName;
  final int keysFound;
  final int totalKeys;
  final String? completionTime;
  final VoidCallback onBackToEvent;
  final VoidCallback? onOpenLeaderboard;

  const EventKeyFoundSheet({
    super.key,
    required this.locationName,
    required this.keysFound,
    required this.totalKeys,
    required this.completionTime,
    required this.onBackToEvent,
    this.onOpenLeaderboard,
  });

  static Future<void> show({
    required BuildContext context,
    required String locationName,
    required int keysFound,
    required int totalKeys,
    String? completionTime,
    required VoidCallback onBackToEvent,
    VoidCallback? onOpenLeaderboard,
  }) {
    return showViajaBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: ResponsiveLayout.sheetConstraints(context),
      backgroundColor: AppColors.transparent,
      builder: (_) => EventKeyFoundSheet(
        locationName: locationName,
        keysFound: keysFound,
        totalKeys: totalKeys,
        completionTime: completionTime,
        onBackToEvent: onBackToEvent,
        onOpenLeaderboard: onOpenLeaderboard,
      ),
    );
  }

  bool get _isComplete => keysFound >= totalKeys;

  @override
  Widget build(BuildContext context) {
    return ClippedSheetSurface(
      gradient: AppColors.eventHeroNavyGradient,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      padding: EdgeInsets.fromLTRB(
        24,
        14,
        24,
        MediaQuery.viewPaddingOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.eventGlassBorder,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 22),
          _KeyMedallion(isComplete: _isComplete),
          const SizedBox(height: 16),
          Text(
            _isComplete
                ? 'Semua Kode Ditemukan!'
                : 'Kunci $locationName Ditemukan',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.cardWhite,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isComplete
                ? 'Kamu berhak bersaing untuk Grand Prize. Posisimu ditentukan oleh waktu tempuh.'
                : 'Lanjutkan ke pos berikutnya. Semakin cepat semua kode ditemukan, semakin tinggi peringkatmu.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.45,
              color: AppColors.eventMutedOnDark,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Kunci',
                  value: '$keysFound/$totalKeys',
                  icon: Icons.vpn_key_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: _isComplete ? 'Waktu tempuh' : 'Sisa pos',
                  value: _isComplete
                      ? (completionTime ?? '—')
                      : '${totalKeys - keysFound} pos',
                  icon: _isComplete ? Icons.timer_outlined : Icons.flag_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isComplete && onOpenLeaderboard != null
                  ? onOpenLeaderboard
                  : onBackToEvent,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.cardWhite,
                foregroundColor: AppColors.eventNavyStart,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                elevation: 0,
              ),
              child: Text(
                _isComplete ? 'Lihat Klasemen' : 'Kembali ke Rute Event',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          if (_isComplete)
            TextButton(
              onPressed: onBackToEvent,
              child: Text(
                'Kembali ke event',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.infoCyan,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyMedallion extends StatelessWidget {
  final bool isComplete;

  const _KeyMedallion({required this.isComplete});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.eventGlassFill,
        border: Border.all(
          color: isComplete ? AppColors.rewardAmber : AppColors.infoCyan,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isComplete ? AppColors.rewardAmber : AppColors.infoCyan)
                .withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        isComplete ? Icons.emoji_events_rounded : Icons.vpn_key_rounded,
        size: 38,
        color: isComplete ? AppColors.rewardAmber : AppColors.infoCyan,
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.eventGlassFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.eventGlassBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.infoCyan),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AppColors.eventMutedOnDark,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.cardWhite,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
